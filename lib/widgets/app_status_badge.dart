import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Crisp tinted pill/tag badge for discounts, order statuses, and metadata.
class AppStatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? backgroundColor;
  final IconData? icon;
  final bool pill;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.icon,
    this.pill = false,
  });

  factory AppStatusBadge.orderStatus(String status) {
    switch (status) {
      case 'Selesai':
        return const AppStatusBadge(
          label: 'Selesai',
          color: AppColors.success,
          backgroundColor: AppColors.successLight,
          pill: true,
        );
      case 'Dikirim':
        return const AppStatusBadge(
          label: 'Dikirim',
          color: AppColors.primary,
          backgroundColor: AppColors.primaryLight,
          pill: true,
        );
      case 'Dibatalkan':
        return const AppStatusBadge(
          label: 'Dibatalkan',
          color: AppColors.danger,
          backgroundColor: AppColors.dangerLight,
          pill: true,
        );
      default:
        return AppStatusBadge(
          label: status,
          color: AppColors.warning,
          backgroundColor: AppColors.warningLight,
          pill: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? color.withValues(alpha: 0.12);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: pill ? 10 : 6,
        vertical: pill ? 4 : 2.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          pill ? AppColors.radiusPill : AppColors.radiusXs,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: pill ? 11 : 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
