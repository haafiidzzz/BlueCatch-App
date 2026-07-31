import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/address.dart';
import '../services/address_service.dart';

// Form untuk menambah atau mengedit alamat pengiriman.
class AddressFormScreen extends StatefulWidget {
  final Address? existing;

  const AddressFormScreen({super.key, this.existing});

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _labelController;
  late final TextEditingController _recipientController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  bool _isDefault = false;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _labelController = TextEditingController(text: existing?.label ?? '');
    _recipientController = TextEditingController(text: existing?.recipientName ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _addressController = TextEditingController(text: existing?.fullAddress ?? '');
    _cityController = TextEditingController(text: existing?.city ?? '');
    _isDefault = existing?.isDefault ?? false;
  }

  @override
  void dispose() {
    _labelController.dispose();
    _recipientController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await AddressService.updateAddress(
          id: widget.existing!.id,
          label: _labelController.text.trim(),
          recipientName: _recipientController.text.trim(),
          phone: _phoneController.text.trim(),
          fullAddress: _addressController.text.trim(),
          city: _cityController.text.trim(),
          isDefault: _isDefault,
        );
      } else {
        await AddressService.addAddress(
          label: _labelController.text.trim(),
          recipientName: _recipientController.text.trim(),
          phone: _phoneController.text.trim(),
          fullAddress: _addressController.text.trim(),
          city: _cityController.text.trim(),
          isDefault: _isDefault,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan alamat: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(labelText: label);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Alamat' : 'Tambah Alamat',
          style: const TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _labelController,
              decoration: _fieldDecoration('Label Alamat (contoh: Rumah, Kantor)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Label wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _recipientController,
              decoration: _fieldDecoration('Nama Penerima'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama penerima wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: _fieldDecoration('Nomor HP Penerima'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Nomor HP wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cityController,
              decoration: _fieldDecoration('Kota/Kabupaten'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Kota wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: _fieldDecoration('Alamat Lengkap (jalan, no rumah, RT/RW, patokan)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppColors.radiusMd),
                boxShadow: AppColors.shadowCard,
              ),
              child: SwitchListTile(
                value: _isDefault,
                onChanged: (value) => setState(() => _isDefault = value),
                activeColor: AppColors.primary,
                title: const Text('Jadikan alamat utama',
                    style: TextStyle(fontSize: 13.5, color: AppColors.textDark, fontWeight: FontWeight.w600)),
                subtitle: const Text('Dipakai otomatis saat checkout',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Simpan Alamat', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}