import 'package:flutter/material.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/features/profile/data/models/activity_notification_model.dart';

/// Reusable Notification Item Card for Activity Feed.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.isDark,
    super.key,
  });
  final ActivityNotificationModel notification;
  final bool isDark;

  IconData _getIcon() {
    switch (notification.type) {
      case NotificationType.sync:
        return Icons.sync_rounded;
      case NotificationType.queue:
        return Icons.queue_play_next_rounded;
      case NotificationType.conflict:
        return Icons.gavel_rounded;
      case NotificationType.settings:
        return Icons.palette_outlined;
      case NotificationType.system:
        return Icons.info_outline_rounded;
    }
  }

  Color _getColor() {
    switch (notification.type) {
      case NotificationType.sync:
        return AppColors.statusDelivered;
      case NotificationType.queue:
        return AppColors.primary;
      case NotificationType.conflict:
        return AppColors.error;
      case NotificationType.settings:
        return AppColors.statusPacked;
      case NotificationType.system:
        return AppColors.info;
    }
  }

  String _formatTimestamp(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 16,
        opacity: isDark ? 0.12 : 0.6,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getIcon(), size: 20, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : AppColors.textLight,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                      ),
                      Text(
                        _formatTimestamp(notification.timestamp),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? AppColors.outlineVariantLight
                              : AppColors.outlineLight,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.outlineVariantLight
                          : AppColors.outlineLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
