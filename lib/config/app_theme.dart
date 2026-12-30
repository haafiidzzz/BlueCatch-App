import 'package:flutter/material.dart';

/// Design tokens for BlueCatch — Marine Marketplace visual identity.
///
/// Harmonizes:
/// - Tokopedia: clean neutral canvas, scannable product cards, effortless flows.
/// - Shopee: lively discovery, category exploration, engaging promo surfaces.
/// - BRI Mobile: disciplined typography, spacing rhythm, trustworthy polish.
class AppColors {
  AppColors._();

  // Brand — BlueCatch Ocean Identity.
  static const Color primary = Color(0xFF07558C);      // Deep Ocean Blue
  static const Color primaryDark = Color(0xFF053D66);  // Darker Navy Anchor
  static const Color secondary = Color(0xFF1685C5);    // Ocean Blue
  static const Color accent = Color(0xFF35B9C8);       // Fresh Aqua

  // Tints & soft borders.
  static const Color primaryLight = Color(0xFFEAF3FA);
  static const Color primaryBorder = Color(0xFFC5DEEF);
  static const Color aquaLight = Color(0xFFE7F7F9);
  static const Color aquaBorder = Color(0xFFB5E6EC);

  // Neutral canvas & surfaces.
  static const Color bg = Color(0xFFF7F9FC);            // Off-white
  static const Color surface = Color(0xFFFFFFFF);       // Pure White
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color surfacePressed = Color(0xFFEBF0F6);

  // Typography inks.
  static const Color textDark = Color(0xFF172B3A);      // Dark Navy
  static const Color textSecondary = Color(0xFF4F6272); // Readable Slate
  static const Color textGrey = Color(0xFF84919C);      // Muted Gray
  static const Color textDisabled = Color(0xFFA8B4BF);

  // Borders & hairlines.
  static const Color border = Color(0xFFE3E9F0);
  static const Color borderStrong = Color(0xFFCAD4DF);
  static const Color divider = Color(0xFFEDF2F7);

  // Semantic colors.
  static const Color success = Color(0xFF129A63);       // Fresh Green
  static const Color successLight = Color(0xFFE7F8F0);
  static const Color danger = Color(0xFFD63B47);        // Discount / Error
  static const Color dangerLight = Color(0xFFFDECEF);
  static const Color warning = Color(0xFFC96E0B);       // Pending / Low stock
  static const Color warningLight = Color(0xFFFFF4E5);
  static const Color amber = Color(0xFFE5A11A);         // Star rating
  static const Color amberLight = Color(0xFFFFF8E6);

  // Consistent corner radii.
  static const double radiusXs = 6;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Subtle shadows.
  static List<BoxShadow> get shadowCard => [
        BoxShadow(
          color: const Color(0xFF072B47).withValues(alpha: 0.045),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get shadowFloating => [
        BoxShadow(
          color: const Color(0xFF072B47).withValues(alpha: 0.10),
          blurRadius: 18,
          offset: const Offset(0, 5),
        ),
      ];

  static List<BoxShadow> get shadowBar => [
        BoxShadow(
          color: const Color(0xFF072B47).withValues(alpha: 0.07),
          blurRadius: 16,
          offset: const Offset(0, -4),
        ),
      ];

  // Restrained, authoritative brand gradients.
  static const LinearGradient brandHeaderGradient = LinearGradient(
    colors: [Color(0xFF07558C), Color(0xFF1685C5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient deepOceanGradient = LinearGradient(
    colors: [Color(0xFF053D66), Color(0xFF07558C), Color(0xFF0D6CA8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient promoAccentGradient = LinearGradient(
    colors: [Color(0xFF07558C), Color(0xFF1685C5), Color(0xFF35B9C8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// 8px spacing rhythm.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Shared typography scale with tabular figures for prices, codes, and ratings.
class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const TextStyle priceLg = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    letterSpacing: -0.4,
    fontFeatures: tabular,
  );

  static const TextStyle priceMd = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    letterSpacing: -0.2,
    fontFeatures: tabular,
  );

  static const TextStyle priceSm = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    letterSpacing: -0.2,
    fontFeatures: tabular,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    letterSpacing: -0.25,
  );

  static const TextStyle pageTitle = TextStyle(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
    letterSpacing: -0.2,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textGrey,
  );
}

/// Format number as Indonesian Rupiah, e.g. 25000 -> Rp25.000.
String formatRupiah(num value) {
  final s = value.toStringAsFixed(0);
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final remaining = s.length - i;
    buf.write(s[i]);
    if (remaining > 1 && remaining % 3 == 1) buf.write('.');
  }
  return 'Rp$buf';
}

/// Format kilogram cleanly, e.g. 1.0 -> "1", 1.5 -> "1,5".
String formatKg(double kg) {
  if (kg == kg.roundToDouble()) return kg.toInt().toString();
  return kg.toStringAsFixed(1).replaceAll('.', ',');
}

/// Time-based Indonesian greeting for the home header.
String timeGreeting([DateTime? now]) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 4 && hour < 11) return 'Selamat pagi';
  if (hour >= 11 && hour < 15) return 'Selamat siang';
  if (hour >= 15 && hour < 18) return 'Selamat sore';
  return 'Selamat malam';
}

/// Consistent floating SnackBar feedback across the entire app.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
  bool isSuccess = false,
  Duration duration = const Duration(seconds: 2),
}) {
  final Color bg = isError
      ? AppColors.danger
      : isSuccess
          ? AppColors.success
          : AppColors.primaryDark;
  final IconData icon = isError
      ? Icons.error_outline_rounded
      : isSuccess
          ? Icons.check_circle_outline_rounded
          : Icons.info_outline_rounded;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppColors.radiusSm),
        ),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
