import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Lightweight pulsing skeleton block for loading states (no external package).
class AppSkeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const AppSkeleton({
    super.key,
    this.width,
    required this.height,
    this.radius = AppColors.radiusSm,
  });

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final color = Color.lerp(
          const Color(0xFFE8EEF4),
          const Color(0xFFF3F6F9),
          _controller.value,
        )!;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}

/// Skeleton placeholder matching a single ProductCard inside a 2-col grid.
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton(height: 124, radius: AppColors.radiusMd),
          Padding(
            padding: EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSkeleton(height: 13, width: 110),
                SizedBox(height: 8),
                AppSkeleton(height: 16, width: 84),
                SizedBox(height: 8),
                AppSkeleton(height: 11, width: 120),
                SizedBox(height: 6),
                AppSkeleton(height: 11, width: 72),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Non-scrollable 2-column skeleton grid for product listings.
class ProductGridSkeleton extends StatelessWidget {
  final int itemCount;

  const ProductGridSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.59,
      ),
      itemCount: itemCount,
      itemBuilder: (_, _) => const ProductCardSkeleton(),
    );
  }
}

/// Full-page Home loading skeleton mirroring the real layout proportions.
class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            const AppSkeleton(width: 120, height: 30),
            const Spacer(),
            const AppSkeleton(width: 40, height: 40, radius: AppColors.radiusMd),
          ],
        ),
        const SizedBox(height: 16),
        const AppSkeleton(height: 44, radius: AppColors.radiusMd),
        const SizedBox(height: 16),
        const AppSkeleton(height: 68, radius: AppColors.radiusMd),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            4,
            (_) => const Column(
              children: [
                AppSkeleton(width: 52, height: 52, radius: AppColors.radiusMd),
                SizedBox(height: 8),
                AppSkeleton(width: 44, height: 10),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const AppSkeleton(width: 132, height: 16),
        const SizedBox(height: 12),
        const ProductGridSkeleton(itemCount: 4),
      ],
    );
  }
}
