import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/date_utils.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/utils/string_utils.dart';
import 'package:test_app/features/orders/domain/entities/order_timeline.dart';

class TimelineWidget extends StatelessWidget {
  const TimelineWidget({
    required this.timeline,
    required this.currentStatus,
    super.key,
  });
  final List<OrderTimeline> timeline;
  final String currentStatus;

  bool _isStepCompleted(String step) {
    if (currentStatus == 'Cancelled') {
      return timeline.any((t) => t.status.toLowerCase() == step.toLowerCase());
    }
    final steps = [
      'pending',
      'confirmed',
      'packed',
      'outfordelivery',
      'delivered',
    ];
    final currentIdx = steps.indexOf(currentStatus.toLowerCase());
    final stepIdx = steps.indexOf(step.toLowerCase());
    if (stepIdx == -1) return false;
    return stepIdx <= currentIdx;
  }

  bool _isCurrentStep(String step) {
    return step.toLowerCase() == currentStatus.toLowerCase();
  }

  OrderTimeline? _getTimelineEvent(String step) {
    try {
      return timeline.firstWhere(
        (t) => t.status.toLowerCase() == step.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final isCancelled = currentStatus == 'Cancelled';
    final steps = [
      'Pending',
      'Confirmed',
      'Packed',
      'OutForDelivery',
      if (isCancelled) 'Cancelled' else 'Delivered',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'ORDER TIMELINE',
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: isDark ? Colors.grey[400] : Colors.grey[500],
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: steps.length,
          itemBuilder: (context, index) {
            final step = steps[index];
            final isCompleted = _isStepCompleted(step);
            final isCurrent = _isCurrentStep(step);
            final event = _getTimelineEvent(step);
            final isLast = index == steps.length - 1;

            final stepColor = step == 'Cancelled'
                ? AppColors.statusCancelled
                : isCompleted
                ? AppColors.forStatus(step)
                : (isDark ? const Color(0xFF3D4A5C) : Colors.grey[200]!);

            return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Timeline Track ─────────────────────────────
                      SizedBox(
                        width: 28,
                        child: Column(
                          children: [
                            // Step indicator
                            if (isCompleted)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      stepColor,
                                      stepColor.withValues(alpha: 0.7),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: stepColor.withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            else if (isCurrent)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? AppColors.cardDark
                                      : Colors.white,
                                  border: Border.all(
                                    color: stepColor.withValues(alpha: 0.6),
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child:
                                      Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: stepColor,
                                            ),
                                          )
                                          .animate(
                                            onPlay: (c) =>
                                                c.repeat(reverse: true),
                                          )
                                          .scale(
                                            begin: const Offset(0.7, 0.7),
                                            end: const Offset(1, 1),
                                            duration: 800.ms,
                                          ),
                                ),
                              )
                            else
                              Container(
                                width: 24,
                                height: 24,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDark
                                      ? const Color(0xFF2D3748)
                                      : Colors.grey[100],
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF3D4A5C)
                                        : Colors.grey[300]!,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            // Connector line
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isCompleted
                                        ? LinearGradient(
                                            colors: [
                                              stepColor.withValues(alpha: 0.6),
                                              if (steps.length > index + 1)
                                                AppColors.forStatus(
                                                  steps[index + 1],
                                                ).withValues(alpha: 0.3)
                                              else
                                                Colors.transparent,
                                            ],
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                          )
                                        : null,
                                    color: isCompleted
                                        ? null
                                        : isDark
                                        ? const Color(0xFF2D3748)
                                        : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // ── Content ─────────────────────────────────────
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24, top: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    StringUtils.formatStatus(step),
                                    style: TextStyle(
                                      fontWeight: isCompleted || isCurrent
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isCompleted || isCurrent
                                          ? (isDark
                                                ? AppColors.textDark
                                                : AppColors.textLight)
                                          : (isDark
                                                ? Colors.grey[500]
                                                : Colors.grey[400]),
                                      fontFamily: 'Plus Jakarta Sans',
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: stepColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: stepColor.withValues(
                                            alpha: 0.3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        'Current',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: stepColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (event != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  AppDateUtils.formatDateTime(event.timestamp),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.grey[500]
                                        : Colors.grey[500],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (event.updatedBy.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person_outline,
                                        size: 11,
                                        color: Colors.grey[500],
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        event.updatedBy,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[500],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ] else if (!isCompleted) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Not yet reached',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.grey[600]
                                        : Colors.grey[400],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                .animate()
                .fadeIn(
                  delay: Duration(milliseconds: 100 + index * 80),
                  duration: 400.ms,
                )
                .slideX(
                  begin: -0.05,
                  end: 0,
                  delay: Duration(milliseconds: 100 + index * 80),
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                );
          },
        ),
      ],
    );
  }
}
