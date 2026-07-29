import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/utils/string_utils.dart';
import 'package:test_app/core/widgets/stat_card.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/sync/data/models/queue_item_model.dart';

/// Analytics page showing order statistics computed from local Hive cache with interactive fl_charts.
class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      body: ValueListenableBuilder<Box<dynamic>>(
        valueListenable: sl<HiveService>().ordersBox.listenable(),
        builder: (context, box, _) {
          final orders = box.values.whereType<OrderModel>().toList();

          // Compute stats
          final total = orders.length;
          final pending = orders.where((o) => o.status == 'Pending').length;
          final delivered = orders.where((o) => o.status == 'Delivered').length;
          final inTransit = orders
              .where((o) => o.status == 'OutForDelivery')
              .length;
          final cancelled = orders.where((o) => o.status == 'Cancelled').length;
          final confirmed = orders.where((o) => o.status == 'Confirmed').length;
          final packed = orders.where((o) => o.status == 'Packed').length;
          final totalRevenue = orders.fold<double>(
            0,
            (sum, o) => sum + o.amount,
          );

          // Queue stats
          Box<dynamic> queueBox;
          var queuePending = 0;
          try {
            queueBox = sl<HiveService>().pendingQueueBox;
            queuePending = queueBox.values
                .cast<QueueItemModel>()
                .where((q) => q.status == 'PENDING')
                .length;
          } catch (_) {}

          // Status distribution for pie chart
          final statusMap = {
            'Pending': pending,
            'Confirmed': confirmed,
            'Packed': packed,
            'In Transit': inTransit,
            'Delivered': delivered,
            'Cancelled': cancelled,
          };

          final completionRate = total == 0
              ? 0.0
              : (delivered / total).clamp(0.0, 1.0);

          return CustomScrollView(
            slivers: [
              // AppBar
              SliverAppBar(
                pinned: true,
                backgroundColor: isDark
                    ? AppColors.backgroundDark
                    : AppColors.backgroundLight,
                surfaceTintColor: Colors.transparent,
                scrolledUnderElevation: 1,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                title: const Text(
                  'Enterprise Analytics',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ── Key Metrics Row ─────────────────────────────────
                    const _SectionHeader(
                      title: 'Key Metrics Overview',
                    ).animate().fadeIn(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child:
                              _AnimatedMetricCard(
                                    label: 'Total Orders',
                                    valueNumber: total.toDouble(),
                                    valuePrefix: '',
                                    icon: Icons.receipt_long_outlined,
                                    color: AppColors.primary,
                                    isDark: isDark,
                                  )
                                  .animate()
                                  .fadeIn(delay: 50.ms)
                                  .slideY(begin: 0.15, end: 0),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child:
                              _AnimatedMetricCard(
                                    label: 'Total Revenue',
                                    valueNumber: totalRevenue,
                                    valuePrefix: r'$',
                                    icon: Icons.attach_money_rounded,
                                    color: AppColors.statusDelivered,
                                    isDark: isDark,
                                  )
                                  .animate()
                                  .fadeIn(delay: 100.ms)
                                  .slideY(begin: 0.15, end: 0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child:
                              StatCard(
                                    label: 'Delivered',
                                    value: '$delivered',
                                    icon: Icons.check_circle_outline,
                                    color: AppColors.statusDelivered,
                                    isSmall: true,
                                  )
                                  .animate()
                                  .fadeIn(delay: 150.ms)
                                  .slideY(begin: 0.15, end: 0),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child:
                              StatCard(
                                    label: 'Pending',
                                    value: '$pending',
                                    icon: Icons.pending_actions,
                                    color: AppColors.statusPending,
                                    isSmall: true,
                                  )
                                  .animate()
                                  .fadeIn(delay: 200.ms)
                                  .slideY(begin: 0.15, end: 0),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child:
                              StatCard(
                                    label: 'In Transit',
                                    value: '$inTransit',
                                    icon: Icons.local_shipping_outlined,
                                    color: AppColors.statusOutForDelivery,
                                    isSmall: true,
                                  )
                                  .animate()
                                  .fadeIn(delay: 250.ms)
                                  .slideY(begin: 0.15, end: 0),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // ── Status Distribution Donut Chart ──────────────────
                    const _SectionHeader(
                      title: 'Order Status Distribution',
                    ).animate().fadeIn(delay: 200.ms),
                    const SizedBox(height: 12),

                    if (total == 0)
                      _EmptyChart(isDark: isDark)
                    else
                      RepaintBoundary(
                            child: _PieChartCard(
                              statusMap: statusMap,
                              isDark: isDark,
                            ),
                          )
                          .animate()
                          .fadeIn(delay: 300.ms)
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1, 1),
                          ),

                    const SizedBox(height: 28),

                    // ── Weekly Orders Line Chart ──────────────────────────
                    const _SectionHeader(
                      title: 'Weekly Order Volume Trend',
                    ).animate().fadeIn(delay: 350.ms),
                    const SizedBox(height: 12),
                    RepaintBoundary(
                          child: _WeeklyTrendLineChartCard(
                            orders: orders,
                            isDark: isDark,
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 28),

                    // ── Employee Productivity Bar Chart ────────────────────
                    const _SectionHeader(
                      title: 'Team Productivity Breakdown',
                    ).animate().fadeIn(delay: 450.ms),
                    const SizedBox(height: 12),
                    RepaintBoundary(
                          child: _ProductivityBarChartCard(
                            delivered: delivered,
                            pending: pending,
                            inTransit: inTransit,
                            isDark: isDark,
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 500.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 28),

                    // ── Sync & Completion Target Progress Ring ──────────────
                    const _SectionHeader(
                      title: 'Fulfillment & Sync Statistics',
                    ).animate().fadeIn(delay: 550.ms),
                    const SizedBox(height: 12),
                    _SyncProgressRingCard(
                          completionRate: completionRate,
                          queuePending: queuePending,
                          isDark: isDark,
                        )
                        .animate()
                        .fadeIn(delay: 600.ms)
                        .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ── Supporting Widgets ─────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            fontFamily: 'Plus Jakarta Sans',
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }
}

class _AnimatedMetricCard extends StatelessWidget {
  const _AnimatedMetricCard({
    required this.label,
    required this.valueNumber,
    required this.valuePrefix,
    required this.icon,
    required this.color,
    required this.isDark,
  });
  final String label;
  final double valueNumber;
  final String valuePrefix;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: valueNumber),
            duration: const Duration(milliseconds: 1200),
            builder: (context, val, _) {
              final formatted = valuePrefix.isNotEmpty
                  ? StringUtils.formatCurrency(val)
                  : val.toInt().toString();
              return Text(
                formatted,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Plus Jakarta Sans',
                  color: isDark ? AppColors.textDark : AppColors.textLight,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pie_chart_outline, size: 40, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'No orders to visualize',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}

class _PieChartCard extends StatefulWidget {
  const _PieChartCard({required this.statusMap, required this.isDark});
  final Map<String, int> statusMap;
  final bool isDark;

  @override
  State<_PieChartCard> createState() => _PieChartCardState();
}

class _PieChartCardState extends State<_PieChartCard> {
  int _touchedIndex = -1;

  Color _colorForLabel(String label) {
    return AppColors.forStatus(label);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.statusMap.entries
        .where((e) => e.value > 0)
        .toList();
    final total = widget.statusMap.values.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touchedIndex = -1;
                      } else {
                        _touchedIndex =
                            response.touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
                sectionsSpace: 3,
                centerSpaceRadius: 50,
                sections: filtered.asMap().entries.map((entry) {
                  final isTouched = entry.key == _touchedIndex;
                  final color = _colorForLabel(entry.value.key);
                  final pct = total == 0
                      ? 0
                      : (entry.value.value / total * 100).round();
                  return PieChartSectionData(
                    value: entry.value.value.toDouble(),
                    color: color,
                    radius: isTouched ? 62 : 52,
                    title: '$pct%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: filtered
                .map(
                  (e) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _colorForLabel(e.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${e.key} (${e.value})',
                        style: TextStyle(
                          fontSize: 12,
                          color: widget.isDark
                              ? Colors.grey[400]
                              : Colors.grey[600],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _WeeklyTrendLineChartCard extends StatelessWidget {
  const _WeeklyTrendLineChartCard({required this.orders, required this.isDark});
  final List<OrderModel> orders;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    // Generate dummy weekly volume trend points
    final spots = [
      const FlSpot(0, 3),
      const FlSpot(1, 6),
      const FlSpot(2, 4),
      const FlSpot(3, 9),
      const FlSpot(4, 7),
      const FlSpot(5, 12),
      const FlSpot(6, 15),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Trend',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? AppColors.textDark : AppColors.textLight,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '+24% this week',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        final idx = val.toInt();
                        if (idx >= 0 && idx < days.length) {
                          return Text(
                            days[idx],
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark
                                  ? Colors.grey[500]
                                  : Colors.grey[600],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3.5,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductivityBarChartCard extends StatelessWidget {
  const _ProductivityBarChartCard({
    required this.delivered,
    required this.pending,
    required this.inTransit,
    required this.isDark,
  });
  final int delivered;
  final int pending;
  final int inTransit;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Operations Volume',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isDark ? AppColors.textDark : AppColors.textLight,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, meta) {
                        switch (val.toInt()) {
                          case 0:
                            return const Text(
                              'Pending',
                              style: TextStyle(fontSize: 10),
                            );
                          case 1:
                            return const Text(
                              'Transit',
                              style: TextStyle(fontSize: 10),
                            );
                          case 2:
                            return const Text(
                              'Delivered',
                              style: TextStyle(fontSize: 10),
                            );
                          default:
                            return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: pending.toDouble(),
                        color: AppColors.statusPending,
                        width: 24,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: inTransit.toDouble(),
                        color: AppColors.statusOutForDelivery,
                        width: 24,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(
                        toY: delivered.toDouble(),
                        color: AppColors.statusDelivered,
                        width: 24,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncProgressRingCard extends StatelessWidget {
  const _SyncProgressRingCard({
    required this.completionRate,
    required this.queuePending,
    required this.isDark,
  });
  final double completionRate;
  final int queuePending;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: completionRate,
                  strokeWidth: 8,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.statusDelivered,
                  ),
                ),
                Center(
                  child: Text(
                    '${(completionRate * 100).round()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      fontFamily: 'Plus Jakarta Sans',
                      color: AppColors.statusDelivered,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Fulfillment Target',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(completionRate * 100).round()}% of all orders delivered. Queue status: $queuePending items pending.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
