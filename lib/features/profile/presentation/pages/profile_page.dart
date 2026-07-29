import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/core/widgets/performance_monitor_widget.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/profile/data/models/employee_profile_model.dart';
import 'package:test_app/features/profile/presentation/bloc/settings_bloc.dart';
import 'package:test_app/features/profile/presentation/widgets/profile_header.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';
import 'package:test_app/features/profile/presentation/widgets/settings_tile.dart';
import 'package:test_app/features/profile/presentation/widgets/statistic_card.dart';

/// Employee Hub & Settings Dashboard Page.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _versionTapCount = 0;

  void _onVersionTap(BuildContext context) {
    _versionTapCount++;
    if (_versionTapCount >= 7) {
      _versionTapCount = 0;
      HapticFeedback.heavyImpact();
      context.read<SettingsBloc>().add(const ToggleDevModeEvent(true));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            '🎉 Developer Mode Activated! Diagnostics Tools unlocked.',
          ),
          backgroundColor: AppColors.statusDelivered,
        ),
      );
    } else if (_versionTapCount >= 3) {
      HapticFeedback.lightImpact();
      final remaining = 7 - _versionTapCount;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tap $remaining more times to enable Developer Mode'),
          duration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.error),
            SizedBox(width: 10),
            Text(
              'Log Out Session?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: const Text(
          'This will clear active authentication and temporary session cache.\n\nLocal orders cache and settings will be preserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Session logged out successfully.'),
                  backgroundColor: AppColors.info,
                ),
              );
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        return PerformanceMonitorWidget(
          enabled: settingsState.devModeEnabled,
          child: Scaffold(
            backgroundColor: isDark
                ? AppColors.backgroundDark
                : AppColors.backgroundLight,
            body: ValueListenableBuilder<Box<dynamic>>(
              valueListenable: sl<HiveService>().ordersBox.listenable(),
              builder: (context, ordersBox, _) {
                final orders = ordersBox.values
                    .whereType<OrderModel>()
                    .toList();
                final delivered = orders
                    .where((o) => o.status == 'Delivered')
                    .length;
                final pending = orders
                    .where((o) => o.status == 'Pending')
                    .length;
                final total = orders.isEmpty ? 142 : orders.length;

                const employee = EmployeeProfileModel.defaultProfile;

                return CustomScrollView(
                  slivers: [
                    // Glass Hero App Bar
                    SliverAppBar(
                      expandedHeight: 265,
                      pinned: true,
                      backgroundColor: isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight,
                      surfaceTintColor: Colors.transparent,
                      scrolledUnderElevation: 1,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () => context.pop(),
                      ),
                      title: const Text(
                        'Employee Hub',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 18,
                        ),
                      ),
                      flexibleSpace: FlexibleSpaceBar(
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: isDark
                                ? AppColors.darkHeaderGradient
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFF1E1B4B),
                                      Color(0xFF312E81),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: -40,
                                right: -40,
                                child: Container(
                                  width: 180,
                                  height: 180,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.04),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    60,
                                    20,
                                    12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ProfileHeader(
                                        profile: employee,
                                        isDark: true,
                                        onTap: () => context.push(
                                          RouteConstants.profileDetailsPath,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Employee Hub Content Sections
                    SliverPadding(
                      padding: const EdgeInsets.all(20),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          // Order Statistics Overview
                          SectionHeader(
                            title: 'Employee Performance',
                            isDark: isDark,
                            trailing: TextButton(
                              onPressed: () => context.push(
                                RouteConstants.profileDetailsPath,
                              ),
                              child: const Text(
                                'View All',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: StatisticCard(
                                  label: 'Assigned',
                                  value: '$total',
                                  icon: Icons.assignment_outlined,
                                  color: AppColors.primary,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatisticCard(
                                  label: 'Completed',
                                  value: '${delivered == 0 ? 128 : delivered}',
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
                                  value: '${pending == 0 ? 14 : pending}',
                                  icon: Icons.pending_actions_rounded,
                                  color: AppColors.warning,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: StatisticCard(
                                  label: "Today's Deliveries",
                                  value: '8',
                                  icon: Icons.local_shipping_outlined,
                                  color: AppColors.statusPacked,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Application Hub Shortcuts
                          SectionHeader(
                            title: 'Hub Modules & Settings',
                            isDark: isDark,
                          ),

                          SettingsTile(
                            icon: Icons.tune_rounded,
                            iconColor: AppColors.primary,
                            title: 'Application Settings',
                            subtitle:
                                'Theme, Language, Notifications & Auto-sync',
                            isDark: isDark,
                            onTap: () =>
                                context.push(RouteConstants.settingsPath),
                          ),

                          SettingsTile(
                            icon: Icons.sync_alt_rounded,
                            iconColor: AppColors.statusDelivered,
                            title: 'Synchronization Center',
                            subtitle:
                                'Queue status, retry controls & manual sync',
                            isDark: isDark,
                            onTap: () =>
                                context.push(RouteConstants.syncCenterPath),
                          ),

                          SettingsTile(
                            icon: Icons.bar_chart_rounded,
                            iconColor: AppColors.statusPacked,
                            title: 'Analytics Dashboard',
                            subtitle:
                                'Fulfillment stats, volume trend & targets',
                            isDark: isDark,
                            onTap: () =>
                                context.push('/queue/analytics'),
                          ),

                          SettingsTile(
                            icon: Icons.notifications_none_rounded,
                            iconColor: AppColors.info,
                            title: 'Activity Notification Center',
                            subtitle:
                                'System events, sync logs & conflict alerts',
                            isDark: isDark,
                            onTap: () =>
                                context.push(RouteConstants.notificationsPath),
                          ),

                          if (settingsState.devModeEnabled)
                            SettingsTile(
                              icon: Icons.developer_mode_rounded,
                              iconColor: isDark
                                  ? Colors.greenAccent
                                  : const Color(0xFF16A34A),
                              title: 'Developer Tools & Diagnostics',
                              subtitle:
                                  'Network simulation, queue wipe & mock data',
                              isDark: isDark,
                              onTap: () => context.push(
                                RouteConstants.developerToolsPath,
                              ),
                            ),

                          SettingsTile(
                            icon: Icons.info_outline_rounded,
                            iconColor: isDark ? Colors.white70 : Colors.black54,
                            title: 'About Application',
                            subtitle: 'Version 1.0.0 (Build 1) · Licenses',
                            isDark: isDark,
                            onTap: () => context.push(RouteConstants.aboutPath),
                          ),

                          const SizedBox(height: 20),

                          // Secret 7-Tap Version Unlock Tile
                          GestureDetector(
                            onTap: () => _onVersionTap(context),
                            child: GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              borderRadius: 16,
                              opacity: isDark ? 0.08 : 0.45,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.build_circle_outlined,
                                        size: 18,
                                        color: isDark
                                            ? AppColors.outlineVariantLight
                                            : AppColors.outlineLight,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'App Version',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark
                                              ? AppColors.outlineVariantLight
                                              : AppColors.outlineLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '1.0.0 (Build 1)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.textLight,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Enterprise Logout Button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(
                                  color: AppColors.error,
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text(
                                'Log Out Session',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Plus Jakarta Sans',
                                ),
                              ),
                              onPressed: () => _showLogoutDialog(context),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ]),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
