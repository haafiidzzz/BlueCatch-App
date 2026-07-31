import 'package:flutter/material.dart';
import '../config/app_theme.dart';

// Kategori berbentuk ikon bulat + label di bawahnya.
// Ikon dipilih otomatis dari nama kategori; kategori baru pakai ikon default.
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

  // Mapping nama kategori -> emoji ikon.
  String get _emoji {
    final key = label.toLowerCase();
    if (key == 'semua') return '🛒';
    if (key.contains('ikan')) return '🐟';
    if (key.contains('udang')) return '🦐';
    if (key.contains('cumi')) return '🦑';
    if (key.contains('kepiting')) return '🦀';
    if (key.contains('kerang')) return '🐚';
    if (key.contains('lobster')) return '🦞';
    if (key.contains('gurita')) return '🐙';
    if (key.contains('rumput')) return '🌿';
    if (key.contains('bahan jadi')) return '🍱';
    return '🐠'; // default untuk kategori lain
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // FittedBox membungkus seluruh konten supaya kalau ada kelebihan
      // tinggi sedikit (misal karena pembulatan ukuran grid cell), kontennya
      // otomatis di-scale down dikit alih-alih memicu overflow warning.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Kotak ikon berbentuk persegi ukuran tetap
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : AppColors.shadowCard,
              ),
              alignment: Alignment.center,
              child: Text(_emoji, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: isSelected ? AppColors.primaryDark : AppColors.textDark,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}