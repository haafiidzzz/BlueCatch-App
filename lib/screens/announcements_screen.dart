import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/detail_bottom_sheet.dart';

// Halaman "Info & Update" — pengumuman satu arah dari pihak BlueCatch
// (admin/PT) ke pengguna, misalnya promo, kebijakan baru, atau info fitur.
// Kontennya statis/dummy karena belum ada backend pengumuman; badge unread
// di navbar dikelola oleh HomeScreen (di-reset begitu halaman ini dibuka).
class Announcement {
  final IconData icon;
  final String category;
  final String title;
  final String body;
  final String date;
  final bool isNew;

  const Announcement({
    required this.icon,
    required this.category,
    required this.title,
    required this.body,
    required this.date,
    this.isNew = false,
  });

  static const List<Announcement> all = [
    Announcement(
      icon: Icons.local_shipping_outlined,
      category: 'Promo',
      title: 'Gratis Ongkir Akhir Pekan!',
      body:
          'Nikmati gratis ongkos kirim untuk semua pesanan di atas Rp100.000 '
          'khusus hari Sabtu-Minggu ini. Yuk stok hasil laut segar buat masak '
          'akhir pekan bareng keluarga.',
      date: 'Baru saja',
      isNew: true,
    ),
    Announcement(
      icon: Icons.auto_awesome_outlined,
      category: 'Fitur Baru',
      title: 'Fitur Prediksi Permintaan (AI) Sudah Aktif',
      body:
          'Mitra nelayan sekarang bisa melihat prediksi permintaan harian dari '
          'konsumen B2B lewat menu Analitik, supaya kuota tangkapan lebih '
          'terencana dan hasil laut tidak terbuang.',
      date: '2 jam lalu',
      isNew: true,
    ),
    Announcement(
      icon: Icons.sensors,
      category: 'Info',
      title: 'Peningkatan Sensor IoT Cooler Box',
      body:
          'Kotak pendingin pengiriman kini dilengkapi sensor yang lebih akurat '
          'untuk memantau suhu dan kesegaran hasil laut secara real-time '
          'sampai pesanan tiba di tanganmu. Cek di halaman Lacak Pesanan.',
      date: 'Kemarin',
      isNew: true,
    ),
    Announcement(
      icon: Icons.policy_outlined,
      category: 'Kebijakan',
      title: 'Pembaruan Kebijakan Pengiriman',
      body:
          'Mulai bulan ini, estimasi pengiriman standar berubah menjadi 2-3 '
          'hari kerja untuk menjaga kualitas dan kesegaran produk selama '
          'perjalanan.',
      date: '3 hari lalu',
    ),
    Announcement(
      icon: Icons.event_available_outlined,
      category: 'Info',
      title: 'Jadwal Operasional Hari Libur',
      body:
          'Layanan pesan-antar tetap aktif di hari libur nasional dengan '
          'estimasi pengiriman yang bisa sedikit lebih lama dari biasanya. '
          'Terima kasih atas pengertiannya.',
      date: '1 minggu lalu',
    ),
  ];

  static int get unreadCount => all.where((a) => a.isNew).length;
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
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                    child: Icon(item.icon, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.category,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(item.date, style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(item.title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark)),
              const SizedBox(height: 10),
              Text(item.body,
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textGrey, height: 1.6)),
            ],
          );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Info & Update',
          style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: Announcement.all.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = Announcement.all[index];
          return AppCard(
            onTap: () => _showDetail(context, item),
            padding: const EdgeInsets.all(14),
            radius: AppColors.radiusMd,
            boxShadow: item.isNew ? AppColors.shadowFloating : AppColors.shadowCard,
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                    child: Icon(item.icon, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.bg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(item.category,
                                  style: const TextStyle(
                                      fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w700)),
                            ),
                            if (item.isNew) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                              ),
                            ],
                            const Spacer(),
                            Text(item.date, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(item.title,
                            style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: item.isNew ? FontWeight.w800 : FontWeight.w600,
                                color: AppColors.textDark)),
                        const SizedBox(height: 4),
                        Text(item.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: AppColors.textGrey, height: 1.4)),
                      ],
                    ),
                  ),
                ],
            ),
          );
        },
      ),
    );
  }
}
