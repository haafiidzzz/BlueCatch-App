import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/gradient_hero_banner.dart';

// Halaman "Fase Permintaan (AI)": simulasi fitur prediksi permintaan untuk
// konsumen B2B (restoran/hotel) yang melakukan pre-order. Sistem AI (di sini
// disimulasikan dengan data dummy) menganalisis tren pesanan untuk
// memprediksi permintaan harian dan memberi rekomendasi kuota tangkapan
// kepada nelayan mitra.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  static const List<_DemandPoint> _demandData = [
    _DemandPoint('Sen', 240),
    _DemandPoint('Sel', 265),
    _DemandPoint('Rab', 255),
    _DemandPoint('Kam', 290),
    _DemandPoint('Jum', 270),
    _DemandPoint('Sab', 310),
    _DemandPoint('Min', 300),
    _DemandPoint('Besok', 335, isPrediction: true),
  ];

  @override
  Widget build(BuildContext context) {
    final maxValue = _demandData.map((e) => e.kg).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text(
          'Prediksi Permintaan',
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
          // ============ INTRO FITUR ============
          const GradientHeroBanner(
            icon: Icons.auto_awesome,
            title: 'Fase Permintaan (AI)',
            subtitle: 'Konsumen B2B (restoran/hotel) melakukan pre-order. Sistem AI '
                'menganalisis tren pesanan untuk memprediksi permintaan harian dan '
                'memberi rekomendasi kuota tangkapan pasti kepada nelayan mitra.',
          ),
          const SizedBox(height: 14),

          // ============ RINGKASAN ANGKA ============
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: const [
              _StatTile(
                icon: Icons.trending_up,
                label: 'Prediksi Besok',
                value: '335 kg',
              ),
              _StatTile(
                icon: Icons.inventory_2_outlined,
                label: 'Kuota Direkomendasikan',
                value: '350 kg',
              ),
              _StatTile(
                icon: Icons.query_stats,
                label: 'Akurasi Model',
                value: '92%',
              ),
              _StatTile(
                icon: Icons.storefront_outlined,
                label: 'Mitra B2B Pre-order',
                value: '14 mitra',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ============ GRAFIK TREN PERMINTAAN ============
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        'Tren Permintaan 7 Hari + Prediksi',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.bg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Data dummy',
                        style: TextStyle(fontSize: 10, color: AppColors.textGrey, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _demandData
                      .map((point) => Expanded(child: _DemandBarColumn(point: point, maxValue: maxValue)))
                      .toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _legendDot(AppColors.primary),
                    const SizedBox(width: 6),
                    const Text('Permintaan aktual', style: TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                    const SizedBox(width: 16),
                    _legendDot(AppColors.primaryLight, border: AppColors.primary),
                    const SizedBox(width: 6),
                    const Text('Prediksi AI', style: TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ============ INFORMASI PERIKANAN & KELAUTAN (gaya news feed) ============
          const _InfoNewsSection(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  static Widget _legendDot(Color color, {Color? border}) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: border != null ? Border.all(color: border, width: 1.4) : null,
      ),
    );
  }
}

class _DemandPoint {
  final String label;
  final double kg;
  final bool isPrediction;

  const _DemandPoint(this.label, this.kg, {this.isPrediction = false});
}

// Satu batang di grafik tren permintaan. Tinggi batang dihitung relatif
// terhadap nilai maksimum dalam data supaya proporsional.
class _DemandBarColumn extends StatelessWidget {
  final _DemandPoint point;
  final double maxValue;

  const _DemandBarColumn({required this.point, required this.maxValue});

  static const double _trackHeight = 110;

  @override
  Widget build(BuildContext context) {
    final barHeight = _trackHeight * (point.kg / maxValue);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 16,
          child: point.isPrediction
              ? Center(
                  child: Text(
                    '${point.kg.toInt()}',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
                  ),
                )
              : null,
        ),
        SizedBox(
          height: _trackHeight,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: barHeight,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: point.isPrediction ? AppColors.primaryLight : AppColors.primary,
                border: point.isPrediction ? Border.all(color: AppColors.primary, width: 1.4) : null,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          point.label,
          style: TextStyle(
            fontSize: 10.5,
            color: point.isPrediction ? AppColors.primaryDark : AppColors.textGrey,
            fontWeight: point.isPrediction ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: AppColors.radiusMd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const Spacer(),
          Text(value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark)),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

// ============ SEKSI "Info Perikanan & Kelautan" gaya news feed ============
// Kontennya tetap statis/lokal (bukan berita sungguhan dari API), tapi
// tata letaknya meniru pola news-feed: kartu unggulan besar di atas,
// lalu daftar berita kecil dengan thumbnail + label sumber + kategori.

class _InfoTopic {
  final IconData icon;
  final String title;
  final String description;
  final String category;

  const _InfoTopic({
    required this.icon,
    required this.title,
    required this.description,
    required this.category,
  });
}

class _InfoNewsSection extends StatefulWidget {
  const _InfoNewsSection();

  static const List<_InfoTopic> _topics = [
    _InfoTopic(
      icon: Icons.calendar_month_outlined,
      title: 'Musim Tangkap Ikan',
      description:
          'Musim angin dan arus laut memengaruhi hasil tangkapan nelayan sepanjang tahun. Memahami pola musiman membantu merencanakan stok lebih akurat.',
      category: 'Cuaca',
    ),
    _InfoTopic(
      icon: Icons.eco_outlined,
      title: 'Perikanan Berkelanjutan',
      description:
          'Menangkap ikan sesuai kuota dan ukuran matang tangkap membantu menjaga populasi laut tetap lestari untuk jangka panjang.',
      category: 'Berkelanjutan',
    ),
    _InfoTopic(
      icon: Icons.water_outlined,
      title: 'Kondisi Perairan',
      description:
          'Suhu dan salinitas air laut memengaruhi pola migrasi ikan — salah satu faktor yang turut dipelajari sistem prediksi permintaan.',
      category: 'Cuaca',
    ),
    _InfoTopic(
      icon: Icons.verified_outlined,
      title: 'Tips Memilih Hasil Laut Segar',
      description:
          'Perhatikan mata ikan yang jernih, insang berwarna merah cerah, dan aroma laut yang segar, bukan amis menyengat.',
      category: 'Tips',
    ),
  ];

  @override
  State<_InfoNewsSection> createState() => _InfoNewsSectionState();
}

class _InfoNewsSectionState extends State<_InfoNewsSection> {
  String _selectedCategory = 'Semua';

  static const _categories = ['Semua', 'Cuaca', 'Berkelanjutan', 'Tips'];

  List<_InfoTopic> get _filtered => _selectedCategory == 'Semua'
      ? _InfoNewsSection._topics
      : _InfoNewsSection._topics.where((t) => t.category == _selectedCategory).toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final featured = filtered.isNotEmpty ? filtered.first : null;
    final rest = filtered.length > 1 ? filtered.sublist(1) : <_InfoTopic>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Info Perikanan & Kelautan',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _CategoryChip(
                label: category,
                selected: _selectedCategory == category,
                onTap: () => setState(() => _selectedCategory = category),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (featured != null) _FeaturedNewsCard(topic: featured),
        for (final topic in rest) ...[
          const SizedBox(height: 10),
          _NewsListItem(topic: topic),
        ],
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}

// Label "sumber" kecil (logo bulat + nama) dipakai konsisten di kartu
// unggulan maupun daftar, meniru badge sumber berita pada referensi.
class _SourceTag extends StatelessWidget {
  final Color iconColor;
  final Color iconBackground;

  const _SourceTag({required this.iconColor, required this.iconBackground});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: iconBackground, shape: BoxShape.circle),
          child: Icon(Icons.sailing, size: 10, color: iconColor),
        ),
        const SizedBox(width: 5),
        const Text('BlueCatch Edukasi',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textDark)),
      ],
    );
  }
}

class _FeaturedNewsCard extends StatelessWidget {
  final _InfoTopic topic;

  const _FeaturedNewsCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        boxShadow: AppColors.shadowCard,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 130,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(child: Icon(topic.icon, size: 44, color: Colors.white)),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topic.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 6),
                Text(topic.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey, height: 1.4)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const _SourceTag(iconColor: AppColors.primary, iconBackground: AppColors.primaryLight),
                    const SizedBox(width: 6),
                    const Text('•', style: TextStyle(color: AppColors.textGrey, fontSize: 11)),
                    const SizedBox(width: 6),
                    Text(topic.category, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NewsListItem extends StatelessWidget {
  final _InfoTopic topic;

  const _NewsListItem({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        boxShadow: AppColors.shadowCard,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(topic.icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SourceTag(iconColor: AppColors.primary, iconBackground: AppColors.primaryLight),
                const SizedBox(height: 5),
                Text(topic.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                const SizedBox(height: 4),
                Text(topic.category, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
