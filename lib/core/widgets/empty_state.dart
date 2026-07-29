import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';

/// Animated empty state with bouncing icon, contextual illustration and optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.description,
    required this.icon,
    super.key,
    this.onActionPressed,
    this.actionLabel,
    this.iconColor,
  });

  factory EmptyState.noOrders({VoidCallback? onRefresh}) => EmptyState(
    title: 'No Orders Found',
    description: 'There are no active orders matching your criteria right now.',
    icon: Icons.inventory_2_outlined,
    iconColor: AppColors.primary,
    actionLabel: 'Refresh Orders',
    onActionPressed: onRefresh,
  );

  factory EmptyState.noInternet({VoidCallback? onRetry}) => EmptyState(
    title: 'No Internet Connection',
    description:
        'You are currently offline. OrderSync will save updates locally and sync automatically when online.',
    icon: Icons.wifi_off_rounded,
    iconColor: AppColors.warning,
    actionLabel: 'Retry Connection',
    onActionPressed: onRetry,
  );

  factory EmptyState.noSearchResults({
    required String query,
    VoidCallback? onClear,
  }) => EmptyState(
    title: 'No Search Results',
    description:
        'We couldn\'t find any orders matching "$query". Try searching by another number or customer name.',
    icon: Icons.search_off_rounded,
    iconColor: AppColors.info,
    actionLabel: 'Clear Search',
    onActionPressed: onClear,
  );

  factory EmptyState.noQueue({VoidCallback? onSync}) => EmptyState(
    title: 'Queue is Empty',
    description:
        'All local changes have been synchronized with the enterprise server.',
    icon: Icons.cloud_done_outlined,
    iconColor: AppColors.success,
    actionLabel: 'Sync Check',
    onActionPressed: onSync,
  );

  factory EmptyState.noAnalytics() => const EmptyState(
    title: 'No Analytics Data',
    description:
        'Create or load orders to view real-time sales distribution and delivery statistics.',
    icon: Icons.analytics_outlined,
    iconColor: AppColors.statusPacked,
  );

  factory EmptyState.noNotifications() => const EmptyState(
    title: 'No Notifications',
    description:
        "You're all caught up! Important synchronization alerts will appear here.",
    icon: Icons.notifications_none_rounded,
    iconColor: AppColors.primary,
  );
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onActionPressed;
  final String? actionLabel;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final color = iconColor ?? AppColors.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated floating icon
            Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.15),
                        color.withValues(alpha: 0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: color.withValues(alpha: 0.15),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 42, color: color),
                )
                .animate(
                  onPlay: (c) => Animate.defaultDuration == Duration.zero
                      ? c.stop()
                      : c.repeat(reverse: true),
                )
                .moveY(
                  begin: 0,
                  end: -8,
                  duration: 2.seconds,
                  curve: Curves.easeInOut,
                ),
            const SizedBox(height: 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFamily: 'Plus Jakarta Sans',
                letterSpacing: -0.3,
              ),
            ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.textDark.withValues(alpha: 0.5)
                    : AppColors.outlineLight,
                height: 1.6,
              ),
            ).animate().fadeIn(delay: 200.ms),
            if (onActionPressed != null && actionLabel != null) ...[
              const SizedBox(height: 28),
              SizedBox(
                width: 200,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(
                    actionLabel!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  onPressed: onActionPressed,
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),
            ],
          ],
        ),
      ),
    );
  }
}
