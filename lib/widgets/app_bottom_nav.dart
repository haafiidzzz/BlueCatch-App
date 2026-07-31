import 'package:flutter/material.dart';
import '../config/app_theme.dart';

class AppBottomNavItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const AppBottomNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

// Bottom nav bar mengambang: item aktif ditampilkan dengan ikon di dalam
// kotak rounded solid primaryDark (mengikuti gaya referensi), item lain
// tetap ikon+label abu-abu polos.
class AppBottomNav extends StatelessWidget {
  final List<AppBottomNavItem> items;
  final int activeIndex;

  const AppBottomNav({
    super.key,
    required this.items,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _NavItem(
                    item: items[i],
                    isActive: i == activeIndex,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final AppBottomNavItem item;
  final bool isActive;

  const _NavItem({required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primaryDark : Colors.transparent,
                borderRadius: BorderRadius.circular(AppColors.radiusSm + 2),
              ),
              child: Icon(
                item.icon,
                color: isActive ? Colors.white : AppColors.textGrey,
                size: 22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: isActive ? AppColors.primaryDark : AppColors.textGrey,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
