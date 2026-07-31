import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/address.dart';
import '../services/address_service.dart';
import 'address_form_screen.dart';

// Halaman daftar alamat tersimpan milik user.
// Punya 2 mode:
// - Mode kelola (default): dari menu Profil, bisa tambah/edit/hapus/set utama.
// - Mode pilih (selectMode: true): dari Checkout, tap alamat langsung
//   mengembalikan Address yang dipilih ke halaman sebelumnya.
class AddressListScreen extends StatefulWidget {
  final bool selectMode;

  const AddressListScreen({super.key, this.selectMode = false});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
  List<Address> _addresses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    setState(() => _isLoading = true);
    try {
      final addresses = await AddressService.fetchMyAddresses();
      if (!mounted) return;
      setState(() {
        _addresses = addresses;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat alamat')),
      );
    }
  }

  Future<void> _openForm({Address? existing}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => AddressFormScreen(existing: existing)),
    );
    if (result == true) _loadAddresses();
  }

  Future<void> _handleDelete(Address address) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Alamat?'),
        content: Text('Alamat "${address.label}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await AddressService.deleteAddress(address.id);
      _loadAddresses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus alamat')),
      );
    }
  }

  Future<void> _handleSetDefault(Address address) async {
    try {
      await AddressService.setDefault(address.id);
      _loadAddresses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menjadikan alamat utama')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(
          widget.selectMode ? 'Pilih Alamat Pengiriman' : 'Alamat Tersimpan',
          style: const TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _addresses.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                          child: const Icon(Icons.location_off_outlined, size: 40, color: AppColors.primary),
                        ),
                        const SizedBox(height: 16),
                        const Text('Belum ada alamat tersimpan',
                            style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  itemCount: _addresses.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusPill)),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Alamat', style: TextStyle(fontWeight: FontWeight.w700)),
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
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppColors.radiusMd),
            boxShadow: address.isDefault ? AppColors.shadowFloating : AppColors.shadowCard,
            border: address.isDefault ? Border.all(color: AppColors.primary, width: 1.4) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      address.label,
                      style: const TextStyle(
                          color: AppColors.primaryDark, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (address.isDefault) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.check_circle, color: AppColors.primary, size: 14),
                    const SizedBox(width: 2),
                    const Text('Utama',
                        style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600)),
                  ],
                  const Spacer(),
                  if (!selectMode)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textGrey),
                      onSelected: (value) {
                        if (value == 'default') onSetDefault();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (context) => [
                        if (!address.isDefault)
                          const PopupMenuItem(value: 'default', child: Text('Jadikan Alamat Utama')),
                        const PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${address.recipientName} • ${address.phone}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textDark),
              ),
              const SizedBox(height: 4),
              Text(
                address.shortSummary,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 12.5, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
