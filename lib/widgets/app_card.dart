import 'package:flutter/material.dart';
import '../config/app_theme.dart';

// Kartu putih rounded + shadow lembut, dipakai di seluruh app sebagai
// pengganti pola border+shadow tipis yang sebelumnya diduplikasi di
// beberapa layar (mis. _CardShell di checkout_screen & order_tracking_screen).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final List<BoxShadow>? boxShadow;
  final Color color;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppColors.radiusLg,
    this.onTap,
    this.boxShadow,
    this.color = AppColors.surface,
  });

  @override
  Widget build(BuildContext context) {
    final decoratedChild = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: boxShadow ?? AppColors.shadowCard,
      ),
      child: child,
    );

    if (onTap == null) return decoratedChild;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: decoratedChild,
      ),
    );
  }
}
