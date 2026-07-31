import 'package:flutter/material.dart';
import '../config/app_theme.dart';

// Bar putih rounded-top dengan shadow di bagian bawah layar, dipakai untuk
// area CTA (qty stepper + total + tombol) di product_detail/cart/checkout.
class BottomCtaBar extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const BottomCtaBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppColors.radiusLg),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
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
