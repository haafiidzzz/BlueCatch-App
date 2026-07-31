import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/app_user.dart';
import '../models/order.dart';
import '../services/profile_service.dart';
import '../services/order_service.dart';
import 'order_history_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'address_list_screen.dart';

// Halaman profil user. Sekarang mengambil data akun asli dari Supabase,
// bukan lagi data dummy hardcoded.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser? _user;
  List<Order> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await ProfileService.fetchCurrentUserProfile();
      final orders = await OrderService.fetchMyOrders();
      if (!mounted) return;
      setState(() {
        _user = user;
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleEditProfile() async {
    if (_user == null) return;

    final updatedUser = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(user: _user!),
      ),
    );

    // Kalau EditProfileScreen mengembalikan data terbaru, langsung
    // update tampilan tanpa perlu fetch ulang ke server.
    if (updatedUser != null && mounted) {
      setState(() => _user = updatedUser);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar Akun?'),
        content: const Text('Kamu perlu login lagi untuk belanja.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ProfileService.signOut();
    if (!mounted) return;

    // Kembali ke root: AuthGate di main.dart akan otomatis mendeteksi
    // session sudah null dan menampilkan LoginScreen.
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildHeader(context),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('Preferensi'),
                      const SizedBox(height: 10),
                      _ProfileMenuGroup(items: [
                        _MenuItemData(
                          icon: Icons.edit_outlined,
                          label: 'Edit Profil',
                          onTap: _handleEditProfile,
                        ),
                        _MenuItemData(
                          icon: Icons.bookmark_border,
                          label: 'Alamat Tersimpan',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddressListScreen()),
                            );
                          },
                        ),
                      ]),
                      const SizedBox(height: 24),
                      const _SectionLabel('Aktivitas'),
                      const SizedBox(height: 10),
                      _ProfileMenuGroup(items: [
                        _MenuItemData(
                          icon: Icons.receipt_long_outlined,
                          label: 'Riwayat Pesanan',
                          badge: _orders.isNotEmpty ? _orders.length.toString() : null,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => OrderHistoryScreen(orders: _orders),
                              ),
                            );
                          },
                        ),
                        _MenuItemData(
                          icon: Icons.help_outline,
                          label: 'Bantuan',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const HelpScreen()),
                            );
                          },
                        ),
                      ]),
                      const SizedBox(height: 24),
                      _ProfileMenuGroup(items: [
                        _MenuItemData(
                          icon: Icons.logout,
                          label: 'Keluar',
                          iconColor: AppColors.danger,
                          labelColor: AppColors.danger,
                          onTap: _handleLogout,
                        ),
                      ]),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final initial =
        (_user?.fullName?.isNotEmpty == true ? _user!.fullName![0] : _user?.email[0] ?? '?').toUpperCase();

    return SizedBox(
      height: 232,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 190,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppColors.radiusLg),
                bottomRight: Radius.circular(AppColors.radiusLg),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 18,
                  right: 60,
                  child: _bubbleIcon(Icons.chat_bubble_outline),
                ),
                Positioned(
                  top: 58,
                  right: 100,
                  child: _bubbleIcon(Icons.settings, filled: true),
                ),
                Positioned(
                  top: 42,
                  right: 16,
                  child: _bubbleIcon(Icons.lock_outline, filled: true),
                ),
                Positioned(
                  top: 8,
                  right: 32,
                  child: Icon(Icons.smartphone, size: 60, color: Colors.white.withOpacity(0.9)),
                ),
                SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Profilku',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 120,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppColors.radiusLg),
                boxShadow: AppColors.shadowFloating,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.primaryDark,
                    child: Text(
                      initial,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _user?.fullName?.isNotEmpty == true ? _user!.fullName! : 'Pengguna',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _user?.email ?? '-',
                          style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_user?.phone?.isNotEmpty == true) ...[
                          const SizedBox(height: 2),
                          Text(_user!.phone!, style: const TextStyle(color: AppColors.textGrey, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: _handleEditProfile,
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.edit_outlined, size: 18, color: AppColors.textGrey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubbleIcon(IconData icon, {bool filled = false}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: filled ? AppColors.primaryDark : Colors.white,
        shape: BoxShape.circle,
        boxShadow: AppColors.shadowFloating,
      ),
      child: Icon(icon, size: 16, color: filled ? Colors.white : AppColors.primaryDark),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 13, color: AppColors.textGrey, fontWeight: FontWeight.w600),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final Color? iconColor;
  final Color? labelColor;

  _MenuItemData({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.iconColor,
    this.labelColor,
  });
}

class _ProfileMenuGroup extends StatelessWidget {
  final List<_MenuItemData> items;

  const _ProfileMenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _buildTile(items[i]),
            if (i != items.length - 1)
              const Divider(height: 1, indent: 56, endIndent: 16, color: AppColors.border),
          ],
        ],
      ),
    );
  }

  Widget _buildTile(_MenuItemData item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(AppColors.radiusLg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(item.icon, color: item.iconColor ?? AppColors.textDark, size: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: item.labelColor ?? AppColors.textDark,
                  ),
                ),
              ),
              if (item.badge != null)
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(AppColors.radiusPill),
                  ),
                  child: Text(
                    item.badge!,
                    style: const TextStyle(color: AppColors.primaryDark, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              const Icon(Icons.chevron_right, color: AppColors.textGrey, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
