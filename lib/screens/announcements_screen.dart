import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/detail_bottom_sheet.dart';

/// Prototype sample announcements list aligned with the unified design system.
class Announcement {
  final IconData icon;
  final String category;
  final String title;
  final String body;
  final String date;

  const Announcement({
    required this.icon,
    required this.category,
    required this.title,
    required this.body,
    required this.date,
  });

  static const List<Announcement> all = [
    Announcement(
      icon: Icons.local_shipping_outlined,
      category: 'Contoh promo',
      title: 'Contoh informasi ongkos kirim',
      body:
          'Contoh konten promosi. Pada prototype ini ongkos kirim tetap ditampilkan dan dihitung di halaman konfirmasi pesanan.',
      date: 'Konten contoh',
    ),
    Announcement(
      icon: Icons.inventory_2_outlined,
      category: 'Contoh info',
      title: 'Contoh informasi produk',
      body:
          'Informasi katalog pada prototype mengikuti data produk yang tersedia. Tidak ada layanan prediksi atau analitik pembeli.',
      date: 'Konten contoh',
    ),
    Announcement(
      icon: Icons.sync_rounded,
      category: 'Contoh info',
      title: 'Contoh pembaruan pesanan',
      body:
          'Status yang tampil di halaman lacak pesanan berasal dari data pesanan. Prototype ini tidak memakai sensor pengiriman.',
      date: 'Konten contoh',
    ),
  ];
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  void _showDetail(BuildContext context, Announcement item) {
    showAppDetailSheet(
      context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  ),
                  child: Icon(item.icon, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppStatusBadge(
                        label: item.category,
                        color: AppColors.primary,
                        backgroundColor: AppColors.primaryLight,
                      ),
                      const SizedBox(height: 3),
                      Text(item.date, style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              item.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.body,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
                height: 1.55,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Informasi')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: AppBanner(
              message:
                  'Konten berikut hanya contoh untuk prototype, bukan notifikasi aktif.',
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.divider),
                ),
              ),
              child: ListView.separated(
                itemCount: Announcement.all.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 1,
                  indent: 68,
                  color: AppColors.divider,
                ),
                itemBuilder: (context, index) {
                  final item = Announcement.all[index];
                  return InkWell(
                    onTap: () => _showDetail(context, item),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(
                                AppColors.radiusSm,
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    AppStatusBadge(
                                      label: item.category,
                                      color: AppColors.textSecondary,
                                      backgroundColor: AppColors.surfaceSubtle,
                                    ),
                                    const Spacer(),
                                    Text(
                                      item.date,
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
