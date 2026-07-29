import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/features/profile/presentation/widgets/settings_tile.dart';

/// Specialized Switch Setting Tile.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
    required this.isDark,
    super.key,
    this.subtitle,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      iconColor: iconColor,
      title: title,
      subtitle: subtitle,
      isDark: isDark,
      trailing: Switch.adaptive(
        value: value,
        activeColor: AppColors.primary,
        onChanged: (val) {
          HapticFeedback.lightImpact();
          onChanged(val);
        },
      ),
    );
  }
}
