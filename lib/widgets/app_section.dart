import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Flat white section band used between 8px neutral canvas gaps.
/// Mirrors Tokopedia & BRImo mobile architecture so we don't wrap every
/// single group in a floating bordered box.
class AppSection extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool topBorder;
  final bool bottomBorder;

  const AppSection({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color = AppColors.surface,
    this.topBorder = false,
    this.bottomBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border(
          top: topBorder
              ? const BorderSide(color: AppColors.divider, width: 1)
              : BorderSide.none,
          bottom: bottomBorder
              ? const BorderSide(color: AppColors.divider, width: 1)
              : BorderSide.none,
        ),
      ),
      child: child,
    );
  }
}

/// Standardized 8px neutral separator between flat white sections.
class AppSectionGap extends StatelessWidget {
  final double height;

  const AppSectionGap({super.key, this.height = AppSpacing.xs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height);
  }
}
