import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/review.dart';

/// Bottom sheet form for submitting a new product review (demo in-memory).
class ReviewFormSheet extends StatefulWidget {
  final String productId;
  final Function(Review review) onSubmit;

  const ReviewFormSheet({
    super.key,
    required this.productId,
    required this.onSubmit,
  });

  @override
  State<ReviewFormSheet> createState() => _ReviewFormSheetState();
}

class _ReviewFormSheetState extends State<ReviewFormSheet> {
  final _nameController = TextEditingController();
  final _commentController = TextEditingController();
  double _rating = 5;
  String? _error;

  static const _ratingLabels = [
    '',
    'Sangat Kurang',
    'Kurang',
    'Cukup',
    'Baik',
    'Sangat Baik',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final comment = _commentController.text.trim();
    if (name.isEmpty || comment.isEmpty) {
      setState(() => _error = 'Nama dan ulasan wajib diisi');
      return;
    }

    final review = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productId: widget.productId,
      userName: name,
      rating: _rating,
      comment: comment,
      date: DateTime.now(),
    );

    widget.onSubmit(review);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(AppColors.radiusPill),
              ),
            ),
          ),
          const Text(
            'Tulis Ulasan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bagikan pengalamanmu tentang kesegaran dan kualitas produk.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ...List.generate(5, (index) {
                final starValue = index + 1;
                return IconButton(
                  padding: const EdgeInsets.only(right: 6),
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    starValue <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: AppColors.amber,
                    size: 30,
                  ),
                  onPressed: () =>
                      setState(() => _rating = starValue.toDouble()),
                );
              }),
              const SizedBox(width: 6),
              Text(
                _ratingLabels[_rating.toInt()],
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: const InputDecoration(
              labelText: 'Nama',
              hintText: 'Masukkan nama kamu',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _commentController,
            maxLines: 3,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: const InputDecoration(
              labelText: 'Ulasan kamu',
              hintText: 'Bagaimana kualitas dan kesegaran produknya?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _submit,
              child: const Text('Kirim Ulasan'),
            ),
          ),
        ],
      ),
    );
  }
}
