import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';

/// Shimmering skeleton loader using the shimmer package for smooth animations.
class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    required this.width,
    required this.height,
    super.key,
    this.borderRadius,
  });

  /// Standard round card shape skeleton.
  factory SkeletonLoader.card({double? height}) => SkeletonLoader(
    width: double.infinity,
    height: height ?? 160,
    borderRadius: AppTheme.radiusLarge,
  );

  /// Circular shape skeleton (e.g. for avatars).
  factory SkeletonLoader.circle({double size = 48}) =>
      SkeletonLoader(width: size, height: size, borderRadius: 9999);

  /// Line shape skeleton (e.g. for text lines).
  factory SkeletonLoader.line({double width = 120, double height = 16}) =>
      SkeletonLoader(
        width: width,
        height: height,
        borderRadius: AppTheme.radiusSmall,
      );
  final double width;
  final double height;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final r = borderRadius ?? AppTheme.radiusSmall;
    final baseColor = isDark
        ? const Color(0xFF2D3748)
        : const Color(0xFFE2E8F0);
    final highlightColor = isDark
        ? const Color(0xFF3D4A5C)
        : const Color(0xFFF8FAFC);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(r),
        ),
      ),
    );
  }

  /// Full order card skeleton for the dashboard list.
  static Widget orderCardSkeleton() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Builder(
      builder: (context) {
        final isDark = context.isDarkMode;
        final baseColor = isDark
            ? const Color(0xFF2D3748)
            : const Color(0xFFE2E8F0);
        final highlightColor = isDark
            ? const Color(0xFF3D4A5C)
            : const Color(0xFFF8FAFC);

        return Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 120,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    Container(
                      width: 72,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 140,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 80,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  /// Dashboard stats row skeleton.
  static Widget statRowSkeleton() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Builder(
      builder: (context) {
        final isDark = context.isDarkMode;
        final baseColor = isDark
            ? const Color(0xFF2D3748)
            : const Color(0xFFE2E8F0);
        final highlightColor = isDark
            ? const Color(0xFF3D4A5C)
            : const Color(0xFFF8FAFC);

        return Shimmer.fromColors(
          baseColor: baseColor,
          highlightColor: highlightColor,
          child: Row(
            children: List.generate(
              3,
              (i) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  /// Details page skeleton.
  static Widget detailsSkeleton() => Builder(
    builder: (context) {
      final isDark = context.isDarkMode;
      final baseColor = isDark
          ? const Color(0xFF2D3748)
          : const Color(0xFFE2E8F0);
      final highlightColor = isDark
          ? const Color(0xFF3D4A5C)
          : const Color(0xFFF8FAFC);

      return Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// Analytics page skeleton.
  static Widget analyticsSkeleton() => Builder(
    builder: (context) {
      final isDark = context.isDarkMode;
      final baseColor = isDark
          ? const Color(0xFF2D3748)
          : const Color(0xFFE2E8F0);
      final highlightColor = isDark
          ? const Color(0xFF3D4A5C)
          : const Color(0xFFF8FAFC);

      return Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: baseColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// Profile page skeleton.
  static Widget profileSkeleton() => Builder(
    builder: (context) {
      final isDark = context.isDarkMode;
      final baseColor = isDark
          ? const Color(0xFF2D3748)
          : const Color(0xFFE2E8F0);
      final highlightColor = isDark
          ? const Color(0xFF3D4A5C)
          : const Color(0xFFF8FAFC);

      return Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: baseColor,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
