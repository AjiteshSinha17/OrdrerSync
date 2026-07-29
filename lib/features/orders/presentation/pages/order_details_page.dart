import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/date_utils.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/utils/string_utils.dart';
import 'package:test_app/core/widgets/error_state.dart';
import 'package:test_app/core/widgets/neumorphic_card.dart';
import 'package:test_app/core/widgets/primary_button.dart';
import 'package:test_app/core/widgets/secondary_button.dart';
import 'package:test_app/core/widgets/skeleton_loader.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_event.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_state.dart';
import 'package:test_app/features/orders/presentation/widgets/timeline_widget.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({required this.orderId, super.key});
  final String orderId;

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  late OrderDetailsBloc _detailsBloc;
  bool _customerExpanded = true;
  bool _itemsExpanded = true;
  bool _signatureExpanded = true;

  @override
  void initState() {
    super.initState();
    _detailsBloc = sl<OrderDetailsBloc>()..add(LoadDetails(widget.orderId));
  }

  Color _getStatusColor(String status) {
    return AppColors.forStatus(status);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return BlocProvider.value(
      value: _detailsBloc,
      child: Scaffold(
        backgroundColor: isDark
            ? AppColors.backgroundDark
            : AppColors.backgroundLight,
        body: BlocBuilder<OrderDetailsBloc, OrderDetailsState>(
          builder: (context, state) {
            if (state is OrderDetailsLoading) {
              return Scaffold(
                appBar: AppBar(title: const Text('Order Details')),
                body: SkeletonLoader.detailsSkeleton(),
              );
            }

            if (state is OrderDetailsError) {
              return Scaffold(
                appBar: AppBar(title: const Text('Order Details')),
                body: ErrorState(
                  message: state.message,
                  onRetry: () => _detailsBloc.add(LoadDetails(widget.orderId)),
                ),
              );
            }

            final order = (state is OrderDetailsLoaded)
                ? state.order
                : (state is OrderDetailsRefreshing ? state.oldOrder : null);

            if (order == null) {
              return const SizedBox.shrink();
            }

            final statusColor = _getStatusColor(order.status);
            final isFinalState =
                order.status == 'Delivered' || order.status == 'Cancelled';

            return ValueListenableBuilder<Box<dynamic>>(
              valueListenable: sl<HiveService>().conflictsBox.listenable(),
              builder: (context, box, _) {
                final hasConflict = box.values.cast<ConflictItemModel>().any(
                  (c) => c.orderId == order.id && c.status == 'PENDING',
                );

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Sticky Header with Parallax & Blurred Backdrop
                    SliverAppBar(
                      expandedHeight: 200,
                      pinned: true,
                      backgroundColor: isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight,
                      surfaceTintColor: Colors.transparent,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        onPressed: () => context.pop(),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                statusColor,
                                statusColor.withValues(alpha: 0.65),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Hero(
                                          tag: 'order-title-${order.id}',
                                          child: Text(
                                            order.orderNumber,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 24,
                                              fontFamily: 'Plus Jakarta Sans',
                                              letterSpacing: -0.5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Created ${AppDateUtils.formatDateTime(order.createdAt)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.white.withValues(
                                              alpha: 0.8,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      StringUtils.formatStatus(order.status),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                        letterSpacing: 0.3,
                                        fontFamily: 'Plus Jakarta Sans',
                                      ),
                                    ),
                                  ).animate().scale(duration: 300.ms),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Conflict Banner
                    if (hasConflict)
                      SliverToBoxAdapter(
                        child: GestureDetector(
                          onTap: () =>
                              context.push(RouteConstants.conflictPath),
                          child: Container(
                            width: double.maxFinite,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFFF4444), Color(0xFFFF6B6B)],
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.warning_amber_rounded,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Conflict Detected',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                          color: Colors.white,
                                          fontFamily: 'Plus Jakarta Sans',
                                        ),
                                      ),
                                      Text(
                                        'Version mismatch detected. Tap to resolve.',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Body Sections
                    SliverPadding(
                      padding: const EdgeInsets.all(16),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Collapsible Customer Information Card
                          NeumorphicCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => setState(
                                    () =>
                                        _customerExpanded = !_customerExpanded,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'CUSTOMER INFORMATION',
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                              color: Colors.grey[500],
                                            ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(
                                              Icons.phone,
                                              color: AppColors.primary,
                                              size: 20,
                                            ),
                                            onPressed: () {
                                              HapticFeedback.selectionClick();
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Calling ${order.customer.name} at ${order.customer.phone}...',
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                          Icon(
                                            _customerExpanded
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (_customerExpanded) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    order.customer.name,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    order.customer.phone,
                                    style: context.textTheme.bodyMedium
                                        ?.copyWith(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              order.customer.address,
                                              style:
                                                  context.textTheme.bodyMedium,
                                            ),
                                            Text(
                                              '${order.customer.city}, ${order.customer.state} - ${order.customer.postalCode}',
                                              style: context
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color: Colors.grey[600],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 16),

                          // Collapsible Order Items Card with Image Shimmer Placeholders
                          NeumorphicCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InkWell(
                                      onTap: () => setState(
                                        () => _itemsExpanded = !_itemsExpanded,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'ORDER ITEMS (${order.items.length})',
                                            style: context.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 1.2,
                                                  color: Colors.grey[500],
                                                ),
                                          ),
                                          Icon(
                                            _itemsExpanded
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_itemsExpanded) ...[
                                      const SizedBox(height: 12),
                                      ...order.items.map(
                                        (item) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              // Image placeholder with shimmer
                                              Container(
                                                width: 44,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary
                                                      .withValues(alpha: 0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: const Icon(
                                                  Icons.inventory_2_outlined,
                                                  color: AppColors.primary,
                                                  size: 22,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.name,
                                                      style: context
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      'SKU: ${item.sku} • Qty: ${item.quantity}',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey[500],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                StringUtils.formatCurrency(
                                                  item.price * item.quantity,
                                                ),
                                                style: context
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Divider(height: 24),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total Quantity',
                                            style: TextStyle(
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          Text(
                                            order.items
                                                .fold<int>(
                                                  0,
                                                  (sum, i) => sum + i.quantity,
                                                )
                                                .toString(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total Amount',
                                            style: context.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          Text(
                                            StringUtils.formatCurrency(
                                              order.amount,
                                            ),
                                            style: context.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.primary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 150.ms)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 16),

                          // Signature & Delivery Proof Placeholder Card
                          NeumorphicCard(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => setState(
                                    () => _signatureExpanded =
                                        !_signatureExpanded,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'DIGITAL SIGNATURE & PROOF',
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                              color: Colors.grey[500],
                                            ),
                                      ),
                                      Icon(
                                        _signatureExpanded
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        color: Colors.grey,
                                      ),
                                    ],
                                  ),
                                ),
                                if (_signatureExpanded) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    height: 90,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.04)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.grey.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            order.status == 'Delivered'
                                                ? Icons.draw_rounded
                                                : Icons.gesture_outlined,
                                            color: order.status == 'Delivered'
                                                ? AppColors.success
                                                : Colors.grey,
                                            size: 28,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            order.status == 'Delivered'
                                                ? 'Signature Captured on Delivery'
                                                : 'Digital Signature Box (Pending Delivery)',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: isDark
                                                  ? Colors.grey[400]
                                                  : Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 16),

                          // Order Timeline
                          NeumorphicCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ORDER TIMELINE',
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.2,
                                            color: Colors.grey[500],
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    TimelineWidget(
                                      timeline: order.timeline,
                                      currentStatus: order.status,
                                    ),
                                  ],
                                ),
                              )
                              .animate()
                              .fadeIn(delay: 250.ms)
                              .slideY(begin: 0.1, end: 0),
                          const SizedBox(height: 24),

                          // Action button: Update Status
                          if (!isFinalState)
                            PrimaryButton(
                              text: 'Update Status',
                              icon: Icons.edit_road_outlined,
                              onPressed: () async {
                                await context.push(
                                  '/dashboard/order/${order.id}/update',
                                );
                                _detailsBloc.add(
                                  RefreshDetails(widget.orderId),
                                );
                              },
                            )
                          else
                            const SecondaryButton(text: 'Order Finalized'),
                          const SizedBox(height: 24),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
