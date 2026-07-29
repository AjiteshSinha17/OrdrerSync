import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/core/widgets/success_dialog.dart';
import 'package:test_app/features/profile/presentation/bloc/settings_bloc.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';
import 'package:test_app/features/profile/presentation/widgets/settings_tile.dart';
import 'package:test_app/features/profile/presentation/widgets/switch_tile.dart';

/// Application Settings Page.
class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Application Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Theme Selection Section
                SectionHeader(title: 'Theme & Appearance', isDark: isDark),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  opacity: isDark ? 0.12 : 0.6,
                  child: Column(
                    children: [
                      _ThemeOptionTile(
                        title: 'Light Glass Theme',
                        subtitle: 'Clean high-contrast light presentation',
                        icon: Icons.light_mode_outlined,
                        isSelected: state.themeMode == ThemeMode.light,
                        onTap: () {
                          context.read<SettingsBloc>().add(
                            const ChangeThemeEvent(ThemeMode.light),
                          );
                          SuccessDialog.themeChanged(context, isDark: false);
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(height: 8),
                      _ThemeOptionTile(
                        title: 'Dark Neumorphic Glass',
                        subtitle: 'Deep dark mode with ambient glow',
                        icon: Icons.dark_mode_outlined,
                        isSelected: state.themeMode == ThemeMode.dark,
                        onTap: () {
                          context.read<SettingsBloc>().add(
                            const ChangeThemeEvent(ThemeMode.dark),
                          );
                          SuccessDialog.themeChanged(context, isDark: true);
                        },
                        isDark: isDark,
                      ),
                      const SizedBox(height: 8),
                      _ThemeOptionTile(
                        title: 'System Default',
                        subtitle:
                            'Automatically match device operating system theme',
                        icon: Icons.brightness_auto_outlined,
                        isSelected: state.themeMode == ThemeMode.system,
                        onTap: () {
                          context.read<SettingsBloc>().add(
                            const ChangeThemeEvent(ThemeMode.system),
                          );
                          SuccessDialog.themeChanged(context, isDark: isDark);
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Preferences & Language
                SectionHeader(title: 'Regional & Preferences', isDark: isDark),
                SettingsTile(
                  icon: Icons.language_rounded,
                  iconColor: AppColors.primary,
                  title: 'Application Language',
                  subtitle: state.language,
                  isDark: isDark,
                  onTap: () {
                    context.read<SettingsBloc>().add(
                      const ChangeLanguageEvent('English'),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Sync & Connectivity Settings
                SectionHeader(title: 'Synchronization & Data', isDark: isDark),
                SwitchTile(
                  icon: Icons.sync_rounded,
                  iconColor: AppColors.statusDelivered,
                  title: 'Auto Background Sync',
                  subtitle:
                      'Automatically sync pending queue when connection restores',
                  value: state.autoSyncEnabled,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(ToggleAutoSyncEvent(val));
                  },
                  isDark: isDark,
                ),
                SwitchTile(
                  icon: Icons.cell_tower_rounded,
                  iconColor: AppColors.warning,
                  title: 'Sync Over Mobile Data',
                  subtitle:
                      'Allow sync operations when connected to cellular networks',
                  value: state.syncMobileData,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(
                      ToggleMobileDataSyncEvent(val),
                    );
                  },
                  isDark: isDark,
                ),
                SwitchTile(
                  icon: Icons.notifications_active_outlined,
                  iconColor: AppColors.statusPacked,
                  title: 'Activity Notifications',
                  subtitle:
                      'Receive alerts on sync status, queue, and conflict events',
                  value: state.notificationsEnabled,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(
                      ToggleNotificationsEvent(val),
                    );
                  },
                  isDark: isDark,
                ),

                const SizedBox(height: 20),

                // Developer Switch
                SectionHeader(title: 'Advanced & Diagnostics', isDark: isDark),
                SwitchTile(
                  icon: Icons.code_rounded,
                  iconColor: isDark
                      ? Colors.greenAccent
                      : const Color(0xFF16A34A),
                  title: 'Developer Mode Switch',
                  subtitle:
                      'Enable diagnostic tools and developer hub shortcuts',
                  value: state.devModeEnabled,
                  onChanged: (val) {
                    context.read<SettingsBloc>().add(ToggleDevModeEvent(val));
                  },
                  isDark: isDark,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? Colors.white12 : Colors.black12),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? Colors.white70 : Colors.black54),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppColors.textLight,
                    ),
                  ),
                  Text(
                    subtitle,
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
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
