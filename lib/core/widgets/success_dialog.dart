import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Animated success dialog with a checkmark animation.
/// Show after: status update, sync complete, conflict resolved, theme changed.
class SuccessDialog extends StatelessWidget {
  const SuccessDialog({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (context) => SuccessDialog(
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
    );
  }

  static Future<void> orderSynced(
    BuildContext context, {
    required String orderNumber,
  }) {
    return show(
      context,
      title: 'Order Synced',
      message:
          'Order #$orderNumber has been synchronized successfully with the server.',
    );
  }

  static Future<void> queueCompleted(
    BuildContext context, {
    required int count,
  }) {
    return show(
      context,
      title: 'Queue Sync Complete',
      message:
          'All $count pending items in the offline queue have been processed.',
    );
  }

  static Future<void> statusUpdated(
    BuildContext context, {
    required String status,
  }) {
    return show(
      context,
      title: 'Status Updated',
      message: 'Order status updated to "$status" and scheduled for sync.',
    );
  }

  static Future<void> conflictResolved(BuildContext context) {
    return show(
      context,
      title: 'Conflict Resolved',
      message: 'The version mismatch has been resolved and saved.',
    );
  }

  static Future<void> themeChanged(
    BuildContext context, {
    required bool isDark,
  }) {
    return show(
      context,
      title: 'Theme Preference Saved',
      message:
          'Switched to ${isDark ? "Dark Glass" : "Light Enterprise"} theme.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E293B)
              : Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated success icon
            Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                )
                .animate()
                .scale(
                  begin: const Offset(0, 0),
                  end: const Offset(1, 1),
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 200.ms),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 28),
            SizedBox(
              width: double.maxFinite,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  onAction?.call();
                },
                child: Text(
                  actionLabel ?? 'Done',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    fontFamily: 'Plus Jakarta Sans',
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3, end: 0),
          ],
        ),
      ),
    );
  }
}
