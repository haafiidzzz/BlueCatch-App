import 'package:flutter/material.dart';
import '../config/app_theme.dart';

// Gambar hero edge-to-edge dengan tombol ikon bulat mengambang (back,
// favorite, dll) langsung di atas gambar, plus scrim gradient opsional di
// bagian bawah supaya konten yang di-overlay (badge/teks) tetap terbaca.
// Dipakai di product_detail_screen & store_screen.
class HeroImageWithControls extends StatelessWidget {
  final String imageUrl;
  final double height;
  final VoidCallback? onBack;
  final bool isFavorite;
  final ValueChanged<bool>? onFavoriteToggle;
  final Widget? topLeftBadges;
  final Widget? bottomOverlay;
  final IconData placeholderIcon;

  const HeroImageWithControls({
    super.key,
    required this.imageUrl,
    this.height = 300,
    this.onBack,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.topLeftBadges,
    this.bottomOverlay,
    this.placeholderIcon = Icons.set_meal,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: AppColors.primaryLight,
              child: Icon(placeholderIcon, size: 80, color: AppColors.primary),
            ),
          ),
          if (bottomOverlay != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.55)],
                  ),
                ),
                child: bottomOverlay,
              ),
            ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onBack != null)
                    _CircleIconButton(icon: Icons.arrow_back, onTap: onBack!),
                  if (topLeftBadges != null) ...[
                    const SizedBox(width: 10),
                    Expanded(child: topLeftBadges!),
                  ] else
                    const Spacer(),
                  if (onFavoriteToggle != null)
                    _CircleIconButton(
                      icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                      iconColor: isFavorite ? AppColors.danger : AppColors.textDark,
                      onTap: () => onFavoriteToggle!(!isFavorite),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = AppColors.textDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: AppColors.shadowFloating),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}
