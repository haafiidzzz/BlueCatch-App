import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/app_section.dart';
import '../widgets/app_status_badge.dart';
import '../widgets/gradient_hero_banner.dart';

/// Demand forecasting analytics prototype screen aligned to the BlueCatch
/// design system (flat sections, crisp tabular metrics, disciplined chart).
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
    final maxValue =
        _demandData.map((e) => e.kg).reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Prediksi Permintaan')),
      body: ListView(
        children: [
          const AppSection(
            bottomBorder: true,
            child: GradientHeroBanner(
              icon: Icons.insights_rounded,
              title: 'Fase Permintaan (AI)',
              subtitle:
                  'Simulasi prediksi permintaan B2B untuk membantu rekomendasi kuota tangkapan harian bagi nelayan mitra.',
            ),
          ),

          const AppSectionGap(),

          // Compact 2x2 KPI matrix with hairline dividers (BRImo dashboard feel)
          AppSection(
            topBorder: true,
            bottomBorder: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: _MetricCell(
                        label: 'Prediksi Besok',
                        value: '335 kg',
                      ),
                    ),
                    Container(width: 1, height: 76, color: AppColors.divider),
                    const Expanded(
                      child: _MetricCell(
                        label: 'Rekomendasi Kuota',
                        value: '350 kg',
                      ),
                    ),
                  ],
                ),
                const Divider(height: 1, color: AppColors.divider),
                Row(
                  children: [
                    const Expanded(
                      child: _MetricCell(
                        label: 'Akurasi Model',
                        value: '92%',
                      ),
                    ),
                    Container(width: 1, height: 76, color: AppColors.divider),
                    const Expanded(
                      child: _MetricCell(
                        label: 'Mitra B2B Aktif',
                        value: '14 mitra',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const AppSectionGap(),

          // Trend bar chart
          AppSection(
            topBorder: true,
            bottomBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tren Permintaan 7 Hari',
                        style: AppTextStyles.sectionTitle,
                      ),
                    ),
                    AppStatusBadge(
                      label: 'Data Dummy',
                      color: AppColors.textSecondary,
                      backgroundColor: AppColors.surfaceSubtle,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _demandData
                      .map(
                        (point) => Expanded(
                          child: _DemandBarColumn(
                            point: point,
                            maxValue: maxValue,
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _legendDot(AppColors.primary),
                    const SizedBox(width: 6),
                    const Text(
                      'Aktual',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(width: 16),
                    _legendDot(
                      AppColors.primaryLight,
                      border: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Prediksi AI',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const AppSectionGap(),

          const AppSection(
            topBorder: true,
            bottomBorder: true,
            child: _InfoNewsSection(),
          ),
          const SizedBox(height: 24),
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
        border: border != null ? Border.all(color: border, width: 1.5) : null,
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  final String label;
  final String value;

  const _MetricCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              fontFeatures: AppTextStyles.tabular,
            ),
          ),
        ],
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

class _DemandBarColumn extends StatelessWidget {
  final _DemandPoint point;
  final double maxValue;

  const _DemandBarColumn({required this.point, required this.maxValue});

  static const double _trackHeight = 112;

  @override
  Widget build(BuildContext context) {
    final barHeight = _trackHeight * (point.kg / maxValue);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 16,
          child: point.isPrediction
              ? Text(
                  '${point.kg.toInt()}',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontFeatures: AppTextStyles.tabular,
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
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: point.isPrediction
                    ? AppColors.primaryLight
                    : AppColors.primary,
                border: point.isPrediction
                    ? Border.all(color: AppColors.primary, width: 1.4)
                    : null,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          point.label,
          style: TextStyle(
            fontSize: 10.5,
            color:
                point.isPrediction ? AppColors.primary : AppColors.textGrey,
            fontWeight:
                point.isPrediction ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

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
          'Pola angin dan arus laut memengaruhi hasil tangkapan sepanjang tahun dan membantu perencanaan stok.',
      category: 'Cuaca',
    ),
    _InfoTopic(
      icon: Icons.eco_outlined,
      title: 'Perikanan Berkelanjutan',
      description:
          'Menangkap sesuai kuota dan ukuran matang tangkap menjaga ekosistem laut tetap lestari.',
      category: 'Berkelanjutan',
    ),
    _InfoTopic(
      icon: Icons.water_outlined,
      title: 'Kondisi Perairan',
      description:
          'Suhu dan salinitas laut memengaruhi pola migrasi ikan yang dipelajari sistem prediksi.',
      category: 'Cuaca',
    ),
    _InfoTopic(
      icon: Icons.verified_outlined,
      title: 'Tips Memilih Hasil Laut Segar',
      description:
          'Perhatikan mata ikan yang jernih, insang merah cerah, dan aroma laut segar.',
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
      : _InfoNewsSection._topics
          .where((t) => t.category == _selectedCategory)
          .toList();

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Info Perikanan & Kelautan',
          style: AppTextStyles.sectionTitle,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = _selectedCategory == category;
              return InkWell(
                onTap: () => setState(() => _selectedCategory = category),
                borderRadius: BorderRadius.circular(AppColors.radiusPill),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primaryLight
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < filtered.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppColors.radiusSm),
                  ),
                  child: Icon(
                    filtered[i].icon,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        filtered[i].title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        filtered[i].description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'BlueCatch Edukasi • ${filtered[i].category}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
