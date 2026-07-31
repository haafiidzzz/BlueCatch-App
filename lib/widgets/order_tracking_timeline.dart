import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/order.dart';

// Timeline vertikal yang menampilkan progres pesanan: Pesanan Dibuat ->
// Diproses -> Dikirim -> Selesai. Kalau status "Dibatalkan", timeline
// berhenti di langkah terakhir yang tercapai dan ditandai merah.
class OrderTrackingTimeline extends StatelessWidget {
  final Order order;

  const OrderTrackingTimeline({super.key, required this.order});

  static const _steps = [
    _StepInfo(
      label: 'Pesanan Dibuat',
      description: 'Pesananmu berhasil dibuat dan menunggu diproses penjual.',
      icon: Icons.receipt_long,
    ),
    _StepInfo(
      label: 'Diproses',
      description: 'Penjual sedang menyiapkan dan mengemas pesananmu.',
      icon: Icons.inventory_2_outlined,
    ),
    _StepInfo(
      label: 'Dikirim',
      description: 'Pesanan dalam perjalanan menuju alamatmu.',
      icon: Icons.local_shipping_outlined,
    ),
    _StepInfo(
      label: 'Selesai',
      description: 'Pesanan telah sampai. Terima kasih sudah berbelanja!',
      icon: Icons.check_circle_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (order.isCancelled) {
      return _buildCancelled(context);
    }

    // statusStepIndex: -1 (tak dikenal), 0=Diproses, 1=Dikirim, 2=Selesai.
    // +1 karena ada langkah tambahan "Pesanan Dibuat" di paling awal yang
    // selalu tercapai begitu pesanan dibuat.
    final currentStep = order.statusStepIndex + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_steps.length, (index) {
        final isDone = index < currentStep;
        final isCurrent = index == currentStep;
        final isActive = isDone || isCurrent;
        final isLast = index == _steps.length - 1;

        // Timestamp cuma tersedia untuk langkah pertama (tanggal pesanan
        // dibuat) dan langkah status terkini (statusUpdatedAt dari server).
        // Langkah lain tidak dipaksa menampilkan jam palsu.
        String? timestamp;
        if (index == 0) {
          timestamp = _formatDate(order.date);
        } else if (isCurrent && order.statusUpdatedAt != null) {
          timestamp = _formatDate(order.statusUpdatedAt!);
        }

        return _TimelineRow(
          step: _steps[index],
          isActive: isActive,
          isCurrent: isCurrent,
          isLast: isLast,
          timestamp: timestamp,
        );
      }),
    );
  }

  Widget _buildCancelled(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
      ),
      child: const Row(
        children: [
          Icon(Icons.cancel_outlined, color: AppColors.danger, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan Dibatalkan',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Pesanan ini telah dibatalkan.',
                  style: TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${bulan[date.month - 1]}, $jam:$menit';
  }
}

class _StepInfo {
  final String label;
  final String description;
  final IconData icon;

  const _StepInfo({
    required this.label,
    required this.description,
    required this.icon,
  });
}

class _TimelineRow extends StatelessWidget {
  final _StepInfo step;
  final bool isActive;
  final bool isCurrent;
  final bool isLast;
  final String? timestamp;

  const _TimelineRow({
    required this.step,
    required this.isActive,
    required this.isCurrent,
    required this.isLast,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor = isActive ? AppColors.primary : AppColors.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? AppColors.primary : Colors.white,
                  border: Border.all(color: dotColor, width: isActive ? 0 : 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isDoneLine ? AppColors.primary : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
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
                            fontSize: 14,
                            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                            color: isActive ? AppColors.textDark : AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: isActive ? AppColors.textGrey : AppColors.textGrey.withOpacity(0.7),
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
                        color: isActive ? AppColors.primaryDark : AppColors.textGrey,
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

  bool get isDoneLine => isActive && !isCurrent;
}
