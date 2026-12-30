import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/address.dart';
import '../services/address_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_state_view.dart';
import '../widgets/app_status_badge.dart';
import 'address_form_screen.dart';

/// Saved addresses screen supporting both management and checkout selection.
class AddressListScreen extends StatefulWidget {
  final bool selectMode;

  const AddressListScreen({super.key, this.selectMode = false});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  List<Address> _addresses = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final addresses = await AddressService.fetchMyAddresses();
      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat daftar alamat.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openForm({Address? existing}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddressFormScreen(existing: existing),
      ),
    );
    if (result == true) _loadAddresses();
  }

  Future<void> _handleDelete(Address address) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Alamat?'),
        content: Text('Alamat "${address.label}" akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await AddressService.deleteAddress(address.id);
      if (mounted) {
        showAppSnackBar(context, 'Alamat dihapus', isSuccess: true);
      }
      _loadAddresses();
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'Gagal menghapus alamat', isError: true);
    }
  }

  Future<void> _handleSetDefault(Address address) async {
    try {
      await AddressService.setDefault(address.id);
      if (mounted) {
        showAppSnackBar(
          context,
          'Alamat utama diperbarui',
          isSuccess: true,
        );
      }
      _loadAddresses();
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Gagal menjadikan alamat utama',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          widget.selectMode ? 'Pilih Alamat' : 'Alamat Tersimpan',
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : _errorMessage != null
              ? AppStateView.error(
                  title: _errorMessage!,
                  onAction: _loadAddresses,
                )
              : _addresses.isEmpty
                  ? AppStateView(
                      icon: Icons.location_off_outlined,
                      title: 'Belum ada alamat tersimpan',
                      message:
                          'Tambahkan alamat pengiriman agar proses checkout lebih cepat.',
                      actionLabel: 'Tambah Alamat',
                      onAction: () => _openForm(),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _loadAddresses,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
                        itemCount: _addresses.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final address = _addresses[index];
                          return _AddressCard(
                            address: address,
                            selectMode: widget.selectMode,
                            onTap: widget.selectMode
                                ? () => Navigator.pop(context, address)
                                : () => _openForm(existing: address),
                            onDelete: () => _handleDelete(address),
                            onSetDefault: () => _handleSetDefault(address),
                          );
                        },
                      ),
                    ),
      floatingActionButton: _addresses.isEmpty && !_isLoading
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppColors.radiusMd),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Tambah Alamat',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final Address address;
  final bool selectMode;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _AddressCard({
    required this.address,
    required this.selectMode,
    required this.onTap,
    required this.onDelete,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: address.isDefault ? AppColors.primary : AppColors.border,
      color: address.isDefault
          ? AppColors.primaryLight.withValues(alpha: 0.4)
          : AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppStatusBadge(
                label: address.label,
                color: AppColors.primary,
                backgroundColor: AppColors.primaryLight,
              ),
              if (address.isDefault) ...[
                const SizedBox(width: 6),
                const AppStatusBadge(
                  label: 'Utama',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success,
                  backgroundColor: AppColors.successLight,
                ),
              ],
              const Spacer(),
              if (!selectMode)
                SizedBox(
                  height: 28,
                  width: 28,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: AppColors.textGrey,
                    ),
                    onSelected: (value) {
                      if (value == 'default') onSetDefault();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      if (!address.isDefault)
                        const PopupMenuItem(
                          value: 'default',
                          child: Text('Jadikan Alamat Utama'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Hapus',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ),
                    ],
                  ),
                )
              else
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textGrey,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            address.recipientName,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            address.phone,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              fontFeatures: AppTextStyles.tabular,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            address.shortSummary,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
