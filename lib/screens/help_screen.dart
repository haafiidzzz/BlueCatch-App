import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_section.dart';
import '../widgets/gradient_hero_banner.dart';

/// Help center screen with flat hairline FAQ accordion and official contacts.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<_FaqItem> _faqItems = [
    _FaqItem(
      question: 'Bagaimana cara melacak status pesanan saya?',
      answer:
          'Buka menu Pesanan di navigasi bawah atau melalui Profil → Riwayat Pesanan. Status pesanan diperbarui mulai dari Diproses, Dikirim, hingga Selesai.',
    ),
    _FaqItem(
      question: 'Apakah produk hasil laut dijamin segar?',
      answer:
          'Ya. Seluruh produk dikirim langsung dari mitra nelayan dan tambak terpercaya menggunakan kemasan cold chain untuk menjaga kesegaran.',
    ),
    _FaqItem(
      question: 'Metode pembayaran apa saja yang tersedia?',
      answer:
          'BlueCatch mendukung simulasi Transfer Bank, Dompet Digital, dan bayar di tempat (COD) pada halaman konfirmasi pesanan.',
    ),
    _FaqItem(
      question: 'Bagaimana jika produk yang diterima tidak sesuai?',
      answer:
          'Hubungi kontak dukungan di bawah ini maksimal 1×24 jam setelah pesanan diterima dengan menyertakan foto atau video produk.',
    ),
    _FaqItem(
      question: 'Bagaimana cara mengubah data profil saya?',
      answer:
          'Buka menu Profil, lalu pilih "Edit Profil" untuk memperbarui nama lengkap dan nomor HP yang terdaftar.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: ListView(
        children: [
          const AppSection(
            bottomBorder: true,
            child: GradientHeroBanner(
              icon: Icons.support_agent_rounded,
              title: 'Butuh bantuan pesanan?',
              subtitle:
                  'Temukan jawaban cepat di daftar pertanyaan umum atau hubungi tim BlueCatch.',
            ),
          ),
          const AppSectionGap(),
          AppSection(
            topBorder: true,
            bottomBorder: true,
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Text(
                    'Pertanyaan Umum',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
                for (int i = 0; i < _faqItems.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.divider,
                    ),
                  _FaqTile(item: _faqItems[i]),
                ],
              ],
            ),
          ),
          const AppSectionGap(),
          const AppSection(
            topBorder: true,
            bottomBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hubungi Kami', style: AppTextStyles.sectionTitle),
                SizedBox(height: 14),
                _ContactRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: 'support@bluecatch.id',
                ),
                Divider(height: 22, color: AppColors.divider),
                _ContactRow(
                  icon: Icons.phone_outlined,
                  label: 'Call Center',
                  value: '0800-1-BLUECATCH',
                ),
                Divider(height: 22, color: AppColors.divider),
                _ContactRow(
                  icon: Icons.access_time_rounded,
                  label: 'Jam Operasional',
                  value: 'Senin – Sabtu, 08.00 – 20.00 WIB',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'BlueCatch © 2026',
              style: AppTextStyles.caption,
            ),
          ),
          const SizedBox(height: 24),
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
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedAlignment: Alignment.centerLeft,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textGrey,
        title: Text(
          item.question,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
          ),
        ),
        children: [
          Text(
            item.answer,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppColors.radiusSm),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
