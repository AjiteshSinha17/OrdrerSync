import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/features/profile/domain/entities/employee_profile.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';
import 'package:test_app/features/profile/presentation/widgets/statistic_card.dart';

/// Detailed Employee Profile Screen.
class EmployeeProfileDetailsPage extends StatelessWidget {
  const EmployeeProfileDetailsPage({required this.profile, super.key});
  final EmployeeProfile profile;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Employee Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Hero Photo Card
            GlassCard(
              padding: const EdgeInsets.all(24),
              borderRadius: 24,
              opacity: isDark ? 0.15 : 0.6,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      profile.name.isNotEmpty
                          ? profile.name
                                .split(' ')
                                .map((e) => e[0])
                                .take(2)
                                .join()
                          : 'AM',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    profile.name,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textLight,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Store Manager',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.role,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.outlineVariantLight
                          : AppColors.outlineLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Performance Statistics Grid
            SectionHeader(title: 'Order Performance', isDark: isDark),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    label: 'Total Assigned',
                    value: '${profile.totalAssignedOrders}',
                    icon: Icons.assignment_outlined,
                    color: AppColors.primary,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatisticCard(
                    label: 'Completed',
                    value: '${profile.completedOrders}',
                    icon: Icons.check_circle_outline,
                    color: AppColors.statusDelivered,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatisticCard(
                    label: 'Pending',
                    value: '${profile.pendingOrders}',
                    icon: Icons.pending_actions_rounded,
                    color: AppColors.warning,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatisticCard(
                    label: "Today's Deliveries",
                    value: '${profile.todaysDeliveries}',
                    icon: Icons.local_shipping_outlined,
                    color: AppColors.statusPacked,
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Personal Information
            SectionHeader(title: 'Employee Details', isDark: isDark),
            GlassCard(
              padding: const EdgeInsets.all(16),
              opacity: isDark ? 0.12 : 0.6,
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.badge_outlined,
                    label: 'Employee ID',
                    value: profile.employeeId,
                    isDark: isDark,
                  ),
                  const Divider(height: 16),
                  _DetailRow(
                    icon: Icons.email_outlined,
                    label: 'Work Email',
                    value: profile.email,
                    isDark: isDark,
                  ),
                  const Divider(height: 16),
                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Phone Number',
                    value: profile.phone,
                    isDark: isDark,
                  ),
                  const Divider(height: 16),
                  _DetailRow(
                    icon: Icons.map_outlined,
                    label: 'Assigned Region',
                    value: profile.assignedRegion,
                    isDark: isDark,
                  ),
                  const Divider(height: 16),
                  _DetailRow(
                    icon: Icons.schedule_outlined,
                    label: 'Current Shift',
                    value: profile.shift,
                    isDark: isDark,
                  ),
                  const Divider(height: 16),
                  _DetailRow(
                    icon: Icons.calendar_month_outlined,
                    label: 'Join Date',
                    value: profile.joinDate,
                    isDark: isDark,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark
                ? AppColors.outlineVariantLight
                : AppColors.outlineLight,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppColors.textLight,
            ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
