import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/app_user.dart';
import '../services/profile_service.dart';
import '../widgets/app_section.dart';

/// Edit user profile screen (name & phone; email is locked to auth account).
class EditProfileScreen extends StatefulWidget {
  final AppUser user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName ?? '');
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final updatedUser = await ProfileService.updateProfile(
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (!mounted) return;
      showAppSnackBar(
        context,
        'Profil berhasil diperbarui',
        isSuccess: true,
      );
      Navigator.pop(context, updatedUser);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Gagal memperbarui profil: $e',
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
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            AppSection(
              bottomBorder: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Email Terdaftar', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: widget.user.email,
                    readOnly: true,
                    style: const TextStyle(color: AppColors.textSecondary),
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSubtle,
                      helperText:
                          'Email terikat dengan akun dan tidak dapat diubah.',
                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        size: 20,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Nama Lengkap', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama lengkap',
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: AppColors.textGrey,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Nomor HP', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: 081234567890',
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        size: 20,
                        color: AppColors.textGrey,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nomor HP tidak boleh kosong';
                      }
                      if (!RegExp(r'^[0-9+ -]+$').hasMatch(value.trim())) {
                        return 'Nomor HP tidak valid';
                      }
                      return null;
                    },
                  ),
                ],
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
                      : const Text('Simpan Perubahan'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
