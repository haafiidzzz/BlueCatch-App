import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Crisp docked bottom action bar with top hairline and subtle upward shadow.
class BottomCtaBar extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const BottomCtaBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 12),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
        boxShadow: AppColors.shadowBar,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
