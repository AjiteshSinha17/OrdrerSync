import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/app_text_field.dart';
import 'package:test_app/core/widgets/empty_state.dart';
import 'package:test_app/core/widgets/error_state.dart';
import 'package:test_app/core/widgets/loading_indicator.dart';
import 'package:test_app/core/widgets/network_banner.dart';
import 'package:test_app/core/widgets/responsive_layout.dart';
import 'package:test_app/core/widgets/skeleton_loader.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_event.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_state.dart';
import 'package:test_app/features/orders/presentation/widgets/order_card.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';
import 'package:test_app/features/sync/data/services/queue_processor.dart';
import 'package:test_app/features/sync/data/services/sync_scheduler.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  late OrdersBloc _ordersBloc;
  late QueueProcessor _queueProcessor;
  String _selectedStatus = 'All';
  SyncStatus? _lastStatus;
  bool _searchFocused = false;
  final _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  final List<String> _statuses = [
    'All',
    'Pending',
    'Confirmed',
    'Packed',
    'OutForDelivery',
    'Delivered',
    'Cancelled',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _ordersBloc = sl<OrdersBloc>()..add(LoadOrders());
    _queueProcessor = sl<QueueProcessor>()..addListener(_onSyncProgressChanged);
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChangedWithDebounce);
    _searchFocusNode.addListener(() {
      setState(() => _searchFocused = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _queueProcessor.removeListener(_onSyncProgressChanged);
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSyncProgressChanged() {
    if (!mounted) return;
    final progress = _queueProcessor.progress;
    if (_lastStatus != progress.status) {
      _lastStatus = progress.status;
      if (progress.status == SyncStatus.success) {
        _showStatusSnackBar(
          '✓ ${progress.completedItems} orders synced',
          AppColors.success,
        );
        _ordersBloc.add(RefreshOrders());
      } else if (progress.status == SyncStatus.failed) {
        _showStatusSnackBar(
          '⚠ ${progress.failedItems} orders failed to sync',
          AppColors.warning,
        );
        _ordersBloc.add(RefreshOrders());
      } else if (progress.status == SyncStatus.syncing) {
        _showStatusSnackBar('Synchronization started…', AppColors.info);
      }
    }
  }

  void _showStatusSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: 'Plus Jakarta Sans',
          ),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _onScroll() {
    if (_isBottom) _ordersBloc.add(LoadNextPage());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onSearchChangedWithDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        _ordersBloc.add(SearchOrders(_searchController.text));
      }
    });
  }

  void _onFilterChanged(String status) {
    setState(() => _selectedStatus = status);
    _ordersBloc.add(FilterOrders(status));
  }

  Future<void> _onManualSyncPressed() async {
    try {
      await sl<SyncScheduler>().triggerManualSync();
    } catch (e) {
      if (mounted) {
        _showStatusSnackBar(
          e.toString().replaceAll('Exception: ', ''),
          AppColors.error,
        );
      }
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning, Logistics Team 👋';
    if (hour < 17) return 'Good Afternoon, Logistics Team ☀️';
    return 'Good Evening, Logistics Team 🌙';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = context.isDarkMode;
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return BlocProvider.value(
      value: _ordersBloc,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.backgroundDark
            : AppColors.backgroundLight,
        body: RefreshIndicator(
          onRefresh: () async {
            _ordersBloc.add(RefreshOrders());
            await _ordersBloc.stream.firstWhere(
              (s) => s is OrdersLoaded || s is OrdersError,
            );
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // ── Premium Parallax SliverAppBar ──────────────────────
              SliverAppBar(
                expandedHeight: 170,
                pinned: true,
                backgroundColor: isDark
                    ? AppColors.backgroundDark
                    : AppColors.backgroundLight,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 1,
                flexibleSpace: FlexibleSpaceBar(
                  background: RepaintBoundary(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isDark
                            ? AppColors.darkHeaderGradient
                            : const LinearGradient(
                                colors: [Color(0xFFF4F7FB), Color(0xFFEEF2FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                                _getGreeting(),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.3,
                                ),
                              )
                              .animate()
                              .fadeIn(duration: 400.ms)
                              .slideY(begin: -0.2, end: 0),
                          const SizedBox(height: 4),
                          ShaderMask(
                                shaderCallback: (bounds) => AppColors
                                    .primaryGradient
                                    .createShader(bounds),
                                child: const Text(
                                  'OrderSync',
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Plus Jakarta Sans',
                                    color: Colors.white,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 100.ms)
                              .slideX(begin: -0.1, end: 0),
                          const SizedBox(height: 2),
                          Text(
                            'Enterprise Order Operations',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey[500]
                                  : AppColors.outlineLight,
                              letterSpacing: 0.8,
                            ),
                          ).animate().fadeIn(delay: 200.ms),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  ListenableBuilder(
                    listenable: _queueProcessor,
                    builder: (context, _) {
                      final isProcessing = _queueProcessor.isProcessing;
                      return _AppBarAction(
                        icon: isProcessing
                            ? const Icon(Icons.sync, color: AppColors.info)
                                  .animate(
                                    onPlay: (c) =>
                                        Animate.defaultDuration == Duration.zero
                                        ? c.stop()
                                        : c.repeat(),
                                  )
                                  .rotate(duration: 1.2.seconds)
                            : const Icon(Icons.sync),
                        tooltip: 'Sync Now',
                        onPressed: isProcessing ? null : _onManualSyncPressed,
                      );
                    },
                  ),
                  // Conflict badge
                  ValueListenableBuilder<Box<dynamic>>(
                    valueListenable: sl<HiveService>().conflictsBox
                        .listenable(),
                    builder: (context, box, _) {
                      final pending = box.values
                          .cast<ConflictItemModel>()
                          .where((c) => c.status == 'PENDING')
                          .length;
                      if (pending == 0) return const SizedBox.shrink();
                      return Badge(
                        label: Text('$pending'),
                        backgroundColor: AppColors.error,
                        child: _AppBarAction(
                          icon: const Icon(
                            Icons.gavel,
                            color: AppColors.warning,
                          ),
                          tooltip: 'Conflict Resolution',
                          onPressed: () =>
                              context.push(RouteConstants.conflictPath),
                        ),
                      );
                    },
                  ),
                  _AppBarAction(
                    icon: const Icon(Icons.analytics_outlined),
                    tooltip: 'Analytics',
                    onPressed: () => context.push('/queue/analytics'),
                  ),
                  _AppBarAction(
                    icon: const Icon(Icons.person_outline),
                    tooltip: 'Profile',
                    onPressed: () => context.push(RouteConstants.profilePath),
                  ),
                  const SizedBox(width: 4),
                ],
              ),

              // Network offline/online banner
              const SliverToBoxAdapter(child: NetworkBanner()),

              // Stats summary row (Selective rebuild via BlocSelector)
              SliverToBoxAdapter(
                child: BlocSelector<OrdersBloc, OrdersState, List<Order>?>(
                  selector: (state) {
                    if (state is OrdersLoaded) return state.orders;
                    if (state is OrdersLoadingMore) return state.oldOrders;
                    if (state is OrdersRefreshing) return state.oldOrders;
                    return null;
                  },
                  builder: (context, orders) {
                    if (orders == null) {
                      return SkeletonLoader.statRowSkeleton();
                    }
                    final pending = orders
                        .where((o) => o.status == 'Pending')
                        .length;
                    final outForDelivery = orders
                        .where((o) => o.status == 'OutForDelivery')
                        .length;
                    final delivered = orders
                        .where((o) => o.status == 'Delivered')
                        .length;

                    return _StatsRow(
                      pending: pending,
                      outForDelivery: outForDelivery,
                      delivered: delivered,
                    );
                  },
                ),
              ),

              // Animated Search bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _searchFocused
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: AppTextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      hintText: 'Search by order #, customer, address…',
                      prefixIcon: Icons.search_rounded,
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _ordersBloc.add(const SearchOrders(''));
                              },
                            )
                          : null,
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms),
              ),

              // Animated Filter Chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 54,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    itemCount: _statuses.length,
                    itemBuilder: (context, index) {
                      final status = _statuses[index];
                      final isSelected = _selectedStatus == status;
                      final chipColor = status == 'All'
                          ? AppColors.primary
                          : AppColors.forStatus(status);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      chipColor,
                                      chipColor.withValues(alpha: 0.75),
                                    ],
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : isDark
                                ? const Color(0xFF1E293B)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : chipColor.withValues(alpha: 0.3),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: chipColor.withValues(alpha: 0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [],
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _onFilterChanged(status),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              child: Text(
                                status == 'OutForDelivery'
                                    ? 'Out For Delivery'
                                    : status,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : chipColor,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 12,
                                  fontFamily: 'Plus Jakarta Sans',
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Order list or Grid content
              BlocBuilder<OrdersBloc, OrdersState>(
                builder: (context, state) {
                  if (state is OrdersLoading) {
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => SkeletonLoader.orderCardSkeleton(),
                        childCount: 5,
                      ),
                    );
                  }

                  if (state is OrdersError) {
                    return SliverFillRemaining(
                      child: ErrorState(
                        message: state.message,
                        onRetry: () => _ordersBloc.add(LoadOrders()),
                      ),
                    );
                  }

                  if (state is OrdersEmpty) {
                    return SliverFillRemaining(
                      child:
                          state.searchQuery != null &&
                              state.searchQuery!.isNotEmpty
                          ? EmptyState.noSearchResults(
                              query: state.searchQuery!,
                              onClear: () {
                                _searchController.clear();
                                _ordersBloc.add(const SearchOrders(''));
                              },
                            )
                          : EmptyState.noOrders(
                              onRefresh: () => _ordersBloc.add(LoadOrders()),
                            ),
                    );
                  }

                  var orders = <dynamic>[];
                  var showBottomLoader = false;

                  if (state is OrdersLoaded) {
                    orders = state.orders;
                    showBottomLoader = !state.hasReachedMax;
                  } else if (state is OrdersLoadingMore) {
                    orders = state.oldOrders;
                    showBottomLoader = true;
                  } else if (state is OrdersRefreshing) {
                    orders = state.oldOrders;
                  }

                  if (isDesktop) {
                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisExtent: 220,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final order = orders[index] as Order;
                          return RepaintBoundary(
                            child: OrderCard(
                              order: order,
                              animationIndex: index,
                            ),
                          );
                        }, childCount: orders.length),
                      ),
                    );
                  }

                  return SliverMainAxisGroup(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 8),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final order = orders[index] as Order;
                            return RepaintBoundary(
                              child: OrderCard(
                                order: order,
                                animationIndex: index,
                              ),
                            );
                          }, childCount: orders.length),
                        ),
                      ),
                      if (showBottomLoader)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: LoadingIndicator()),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        floatingActionButton: _SyncFAB(
          queueProcessor: _queueProcessor,
          onSync: _onManualSyncPressed,
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Supporting Widgets
// ────────────────────────────────────────────────────────────────────────────

class _AppBarAction extends StatelessWidget {
  const _AppBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: icon,
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(foregroundColor: AppColors.primary),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.pending,
    required this.outForDelivery,
    required this.delivered,
  });
  final int pending;
  final int outForDelivery;
  final int delivered;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              _MiniStat(
                label: 'Pending',
                value: '$pending',
                color: AppColors.statusPending,
                icon: Icons.pending_actions_outlined,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _MiniStat(
                label: 'In Transit',
                value: '$outForDelivery',
                color: AppColors.statusOutForDelivery,
                icon: Icons.local_shipping_outlined,
                isDark: isDark,
              ),
              const SizedBox(width: 8),
              _MiniStat(
                label: 'Delivered',
                value: '$delivered',
                color: AppColors.statusDelivered,
                icon: Icons.check_circle_outline,
                isDark: isDark,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(delay: 150.ms, duration: 400.ms)
        .slideY(begin: 0.1, end: 0, delay: 150.ms, duration: 400.ms);
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.isDark,
  });
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Plus Jakarta Sans',
                    color: color,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncFAB extends StatelessWidget {
  const _SyncFAB({required this.queueProcessor, required this.onSync});
  final QueueProcessor queueProcessor;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: queueProcessor,
      builder: (context, _) {
        final isProcessing = queueProcessor.isProcessing;
        final queueSize = queueProcessor.progress.totalItems;

        if (!isProcessing && queueSize == 0) return const SizedBox.shrink();

        return FloatingActionButton.extended(
              onPressed: isProcessing ? null : onSync,
              backgroundColor: isProcessing
                  ? AppColors.info
                  : AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: isProcessing
                  ? const Icon(Icons.sync, size: 20)
                        .animate(
                          onPlay: (c) =>
                              Animate.defaultDuration == Duration.zero
                              ? c.stop()
                              : c.repeat(),
                        )
                        .rotate(duration: 1.2.seconds)
                  : const Icon(Icons.sync, size: 20),
              label: Text(
                isProcessing ? 'Syncing…' : 'Sync $queueSize Items',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 13,
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.5, end: 0, duration: 300.ms);
      },
    );
  }
}
