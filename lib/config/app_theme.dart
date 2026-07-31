import 'package:flutter/material.dart';

// Palet warna utama aplikasi (biru muda).
// Cukup ubah di sini kalau mau ganti nuansa warna seluruh aplikasi.
class AppColors {
  static const Color primary = Color(0xFF29B6F6); // biru muda
  static const Color primaryDark = Color(0xFF0288D1);
  static const Color primaryLight = Color(0xFFE1F5FE);
  static const Color bg = Color(0xFFF6F9FC);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF1B1D28);
  static const Color textGrey = Color(0xFF9AA0AC);
  static const Color border = Color(0xFFE5EAF1);
  static const Color danger = Color(0xFFFF5252);
  static const Color dangerLight = Color(0xFFFFEBEE);
  static const Color amber = Color(0xFFFFB300);

  // Radius standar dipakai di seluruh app biar bentuknya konsisten
  // (mengikuti gaya kartu & tombol besar rounded ala referensi desain).
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusPill = 999;

  // Shadow lembut pengganti border tipis, dipakai di kartu & elemen mengambang.
  static List<BoxShadow> get shadowCard => [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get shadowFloating => [
        BoxShadow(
          color: Colors.black.withOpacity(0.12),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];
}

// Format angka menjadi rupiah dengan pemisah ribuan, contoh: 25000 -> Rp25.000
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