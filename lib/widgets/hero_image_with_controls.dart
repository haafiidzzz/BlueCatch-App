import 'package:flutter/material.dart';
import '../config/app_theme.dart';

/// Clean edge-to-edge hero image with subtle floating navigation controls.
class HeroImageWithControls extends StatelessWidget {
  final String imageUrl;
  final double height;
  final VoidCallback? onBack;
  final Widget? topRightAction;
  final Widget? bottomOverlay;
  final IconData placeholderIcon;

  const HeroImageWithControls({
    super.key,
    required this.imageUrl,
    this.height = 300,
    this.onBack,
    this.topRightAction,
    this.bottomOverlay,
    this.placeholderIcon = Icons.set_meal_outlined,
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
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                color: AppColors.surfaceSubtle,
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
              );
            },
            errorBuilder: (_, _, _) => Container(
              color: AppColors.primaryLight,
              child: Icon(
                placeholderIcon,
                size: 68,
                color: AppColors.primary,
              ),
            ),
          ),
          // Subtle top scrim for icon legibility
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 88,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          if (bottomOverlay != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.45),
                    ],
                  ),
                ),
                child: bottomOverlay,
              ),
            ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onBack != null)
                    _TranslucentIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onTap: onBack!,
                    ),
                  const Spacer(),
                  ?topRightAction,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TranslucentIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _TranslucentIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppColors.shadowFloating,
            ),
            child: Icon(icon, size: 20, color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}
