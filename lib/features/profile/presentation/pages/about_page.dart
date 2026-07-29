import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/glass_card.dart';
import 'package:test_app/features/profile/presentation/widgets/about_card.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';

/// About Application Screen.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('About Application'),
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
            // App Branding Banner
            GlassCard(
              padding: const EdgeInsets.all(24),
              borderRadius: 24,
              opacity: isDark ? 0.15 : 0.6,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? AppColors.darkHeaderGradient
                          : AppColors.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.sync_alt_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'OrderSync Enterprise',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : AppColors.textLight,
                      fontFamily: 'Plus Jakarta Sans',
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Version 1.0.0 (Build 1)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Production Offline-First Order Management & Sync Suite',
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

            // Environment & Architecture Details
            SectionHeader(title: 'Build & Architecture', isDark: isDark),
            AboutCard(
              label: 'App Name',
              value: 'OrderSync Enterprise',
              icon: Icons.phone_android_rounded,
              isDark: isDark,
            ),
            AboutCard(
              label: 'App Version',
              value: '1.0.0',
              icon: Icons.label_outlined,
              isDark: isDark,
            ),
            AboutCard(
              label: 'Build Number',
              value: '1',
              icon: Icons.build_outlined,
              isDark: isDark,
            ),
            AboutCard(
              label: 'Flutter Framework',
              value: '3.11.4 SDK',
              icon: Icons.flutter_dash,
              isDark: isDark,
            ),
            AboutCard(
              label: 'Backend Server Version',
              value: 'v2.4.0-prod',
              icon: Icons.dns_outlined,
              isDark: isDark,
            ),
            AboutCard(
              label: 'API Endpoint Base URL',
              value: 'https://api.ordersync.enterprise/v1',
              icon: Icons.link_rounded,
              isDark: isDark,
            ),

            const SizedBox(height: 20),

            // Licensing & Attribution
            SectionHeader(title: 'Legal & Attribution', isDark: isDark),
            AboutCard(
              label: 'Developer Team',
              value: 'Google Deepmind & Antigravity',
              icon: Icons.groups_outlined,
              isDark: isDark,
            ),
            AboutCard(
              label: 'Software License',
              value: 'Enterprise Proprietary',
              icon: Icons.verified_user_outlined,
              isDark: isDark,
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Privacy Policy loaded.')),
                      );
                    },
                    child: const Text(
                      'Privacy Policy',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Terms of Service loaded.'),
                        ),
                      );
                    },
                    child: const Text(
                      'Terms of Service',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
