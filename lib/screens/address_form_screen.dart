import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/address.dart';
import '../services/address_service.dart';
import '../widgets/app_section.dart';

/// Form screen for adding or editing a delivery address.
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
    _recipientController =
        TextEditingController(text: existing?.recipientName ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _addressController =
        TextEditingController(text: existing?.fullAddress ?? '');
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
      showAppSnackBar(
        context,
        _isEditing ? 'Alamat diperbarui' : 'Alamat ditambahkan',
        isSuccess: true,
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Gagal menyimpan alamat: $e',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Alamat' : 'Tambah Alamat'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            AppSection(
              bottomBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Label Alamat', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _labelController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Rumah, Kantor, Restoran',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Label wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Nama Penerima', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _recipientController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Nama lengkap penerima',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama penerima wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Nomor HP Penerima', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: 081234567890',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nomor HP wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Kota / Kabupaten', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _cityController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Surabaya',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Kota wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Alamat Lengkap', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Jalan, nomor rumah, RT/RW, patokan',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Alamat wajib diisi'
                        : null,
                  ),
                ],
              ),
            ),
            const AppSectionGap(),
            AppSection(
              topBorder: true,
              bottomBorder: true,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              child: SwitchListTile(
                value: _isDefault,
                onChanged: (value) => setState(() => _isDefault = value),
                activeThumbColor: AppColors.primary,
                title: const Text(
                  'Jadikan alamat utama',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Otomatis terpilih saat proses checkout',
                  style: AppTextStyles.caption,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 48,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _handleSave,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan Alamat'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
