import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/gradient_hero_banner.dart';

// Halaman Pusat Bantuan. Kontennya statis (belum dari backend),
// berisi FAQ umum seputar penggunaan BlueCatch dan info kontak resmi.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<_FaqItem> _faqItems = [
    _FaqItem(
      question: 'Bagaimana cara melacak status pesanan saya?',
      answer:
          'Buka menu Profil, lalu pilih "Riwayat Pesanan". Status pesanan akan '
          'diperbarui secara berkala mulai dari Diproses, Dikirim, hingga Selesai.',
    ),
    _FaqItem(
      question: 'Apakah produk hasil laut dijamin segar?',
      answer:
          'Ya. Seluruh produk dikirim langsung dari mitra nelayan dan tambak '
          'terpercaya, serta dikemas menggunakan sistem cold chain untuk menjaga '
          'kesegaran hingga sampai ke tangan Anda.',
    ),
    _FaqItem(
      question: 'Metode pembayaran apa saja yang tersedia?',
      answer:
          'BlueCatch mendukung transfer bank, e-wallet, dan pembayaran di tempat '
          '(COD) untuk wilayah tertentu. Pilihan metode dapat dilihat pada halaman checkout.',
    ),
    _FaqItem(
      question: 'Bagaimana jika produk yang diterima tidak sesuai?',
      answer:
          'Anda dapat mengajukan komplain melalui kontak resmi di bawah ini '
          'maksimal 1x24 jam setelah pesanan diterima, disertai foto/video produk.',
    ),
    _FaqItem(
      question: 'Bagaimana cara mengubah data profil saya?',
      answer:
          'Buka menu Profil, lalu pilih "Edit Profil" untuk memperbarui nama '
          'lengkap dan nomor HP yang terdaftar.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Pusat Bantuan',
          style: TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const GradientHeroBanner(
            icon: Icons.support_agent_outlined,
            title: 'Pusat Bantuan BlueCatch',
            subtitle: 'Temukan jawaban atas pertanyaan yang sering diajukan, '
                'atau hubungi tim dukungan kami untuk bantuan lebih lanjut.',
          ),
          const SizedBox(height: 20),
          const Text(
            'Pertanyaan Umum',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
          const SizedBox(height: 10),
          ..._faqItems.map((item) => _FaqTile(item: item)),
          const SizedBox(height: 20),
          const Text(
            'Hubungi Kami',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark),
          ),
          const SizedBox(height: 10),
          AppCard(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ContactRow(icon: Icons.email_outlined, label: 'support@bluecatch.id'),
                SizedBox(height: 12),
                _ContactRow(icon: Icons.phone_outlined, label: '0800-1-BLUECATCH'),
                SizedBox(height: 12),
                _ContactRow(icon: Icons.access_time, label: 'Senin - Sabtu, 08.00 - 20.00 WIB'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'BlueCatch © 2026 — Segala hak dilindungi.',
              style: TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}

class _FaqTile extends StatelessWidget {
  final _FaqItem item;

  const _FaqTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        boxShadow: AppColors.shadowCard,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedAlignment: Alignment.centerLeft,
          iconColor: AppColors.primary,
          collapsedIconColor: AppColors.textGrey,
          title: Text(
            item.question,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
          ),
          children: [
            Text(
              item.answer,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ContactRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
          child: Icon(icon, size: 15, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontWeight: FontWeight.w600)),
      ],
    );
  }
}