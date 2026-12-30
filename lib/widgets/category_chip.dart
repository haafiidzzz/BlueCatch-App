import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Crisp category tile for the home screen category grid.
/// Unselected: soft tinted surface with subtle border and ocean-blue icon.
/// Selected: authoritative primary fill with white icon.
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  IconData get _icon {
    final key = label.toLowerCase();
    if (key == 'semua') return Icons.grid_view_rounded;
    if (key.contains('ikan')) return Icons.phishing_rounded;
    if (key.contains('udang')) return Icons.set_meal_rounded;
    if (key.contains('cumi')) return Icons.water_drop_rounded;
    if (key.contains('kepiting')) return Icons.cruelty_free_rounded;
    if (key.contains('kerang')) return Icons.sailing_rounded;
    if (key.contains('lobster')) return Icons.cruelty_free_rounded;
    if (key.contains('gurita')) return Icons.water_rounded;
    if (key.contains('rumput')) return Icons.grass_rounded;
    if (key.contains('bahan jadi')) return Icons.inventory_2_rounded;
    return Icons.category_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppColors.radiusMd),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.primaryBorder,
                width: 1,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.22),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Icon(
              _icon,
              size: 24,
              color: isSelected ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
