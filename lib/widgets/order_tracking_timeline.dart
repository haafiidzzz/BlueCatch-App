import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/order.dart';

/// Refined vertical order progress timeline with clear done/current/pending
/// visual states inspired by BRImo transaction status trackers.
class OrderTrackingTimeline extends StatelessWidget {
  final Order order;

  const OrderTrackingTimeline({super.key, required this.order});

  static const _steps = [
    _StepInfo(
      label: 'Pesanan Dibuat',
      description: 'Pesanan berhasil dibuat dan menunggu konfirmasi penjual.',
    ),
    _StepInfo(
      label: 'Sedang Diproses',
      description: 'Penjual menyiapkan dan mengemas produk dengan cold chain.',
    ),
    _StepInfo(
      label: 'Dalam Pengiriman',
      description: 'Kurir sedang mengantarkan pesanan menuju alamatmu.',
    ),
    _StepInfo(
      label: 'Pesanan Selesai',
      description: 'Pesanan telah diterima. Terima kasih berbelanja di BlueCatch.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (order.isCancelled) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.dangerLight,
          borderRadius: BorderRadius.circular(AppColors.radiusMd),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel_rounded, color: AppColors.danger, size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesanan Dibatalkan',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Pesanan ini telah dibatalkan dan tidak akan diproses.',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final currentStep = order.statusStepIndex + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_steps.length, (index) {
        final isDone = index < currentStep;
        final isCurrent = index == currentStep;
        final isLast = index == _steps.length - 1;

        String? timestamp;
        if (index == 0) {
          timestamp = _formatDate(order.date);
        } else if (isCurrent && order.statusUpdatedAt != null) {
          timestamp = _formatDate(order.statusUpdatedAt!);
        }

        return _TimelineRow(
          step: _steps[index],
          isDone: isDone,
          isCurrent: isCurrent,
          isLast: isLast,
          timestamp: timestamp,
        );
      }),
    );
  }

  String _formatDate(DateTime date) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${bulan[date.month - 1]}, $jam:$menit';
  }
}

class _StepInfo {
  final String label;
  final String description;

  const _StepInfo({required this.label, required this.description});
}

class _TimelineRow extends StatelessWidget {
  final _StepInfo step;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;
  final String? timestamp;

  const _TimelineRow({
    required this.step,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = isDone || isCurrent;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                if (isCurrent)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                else if (isDone)
                  Container(
                    width: 18,
                    height: 18,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  )
                else
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(top: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.borderStrong,
                        width: 1.5,
                      ),
                    ),
                  ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: isDone ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.label,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: isCurrent
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isActive
                                ? AppColors.textDark
                                : AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.description,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: isActive
                                ? AppColors.textSecondary
                                : AppColors.textDisabled,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (timestamp != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      timestamp!,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTextStyles.tabular,
                        color: isCurrent
                            ? AppColors.primary
                            : AppColors.textGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
