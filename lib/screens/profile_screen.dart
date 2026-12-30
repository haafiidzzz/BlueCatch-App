import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../models/app_user.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../services/profile_service.dart';
import '../widgets/app_state_view.dart';
import 'address_list_screen.dart';
import 'analytics_screen.dart';
import 'announcements_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'order_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser? _user;
  List<Order> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final user = await ProfileService.fetchCurrentUserProfile();
      final orders = await OrderService.fetchMyOrders();
      if (!mounted) return;
      setState(() {
        _user = user;
        _orders = orders;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Gagal memuat data akun. Periksa koneksi internet kamu.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleEditProfile() async {
    if (_user == null) return;
    final updatedUser = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user!)),
    );
    if (updatedUser != null && mounted) {
      setState(() => _user = updatedUser);
    }
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk kembali untuk melihat pesanan dan berbelanja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await ProfileService.signOut();
    if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _openOrders() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrderHistoryScreen(orders: _orders)),
    );
  }

  void _openAddresses() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddressListScreen()),
    );
  }

  void _openHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HelpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _user?.fullName?.isNotEmpty == true
        ? _user!.fullName!
        : 'Pengguna BlueCatch';
    final initial = (_user?.fullName?.isNotEmpty == true
            ? _user!.fullName![0]
            : (_user?.email.isNotEmpty == true ? _user!.email[0] : '?'))
        .toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _errorMessage != null
              ? AppStateView.error(
                  title: 'Gagal memuat profil',
                  message: _errorMessage,
                  onAction: _loadData,
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadData,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    children: [
                      AnnotatedRegion<SystemUiOverlayStyle>(
                        value: const SystemUiOverlayStyle(
                          statusBarColor: Colors.transparent,
                          statusBarIconBrightness: Brightness.light,
                          statusBarBrightness: Brightness.dark,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(
                            20,
                            MediaQuery.paddingOf(context).top + 14,
                            20,
                            22,
                          ),
                          decoration: const BoxDecoration(
                            gradient: AppColors.deepOceanGradient,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(AppColors.radiusXl),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Profil',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  Container(
                                    width: 58,
                                    height: 58,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.16),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      initial,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 23,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          displayName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          _user?.email ?? '-',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white.withValues(alpha: 0.78),
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (_user?.phone?.isNotEmpty == true)
                                          Text(
                                            _user!.phone!,
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.72),
                                              fontSize: 11,
                                              fontFeatures: AppTextStyles.tabular,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit Profil',
                                    onPressed: _handleEditProfile,
                                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 17),
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(AppColors.radiusMd),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _ProfileQuickAction(
                                        icon: Icons.receipt_long_outlined,
                                        value: '${_orders.length}',
                                        label: 'Pesanan',
                                        onTap: _openOrders,
                                      ),
                                    ),
                                    Expanded(
                                      child: _ProfileQuickAction(
                                        icon: Icons.location_on_outlined,
                                        label: 'Alamat',
                                        onTap: _openAddresses,
                                      ),
                                    ),
                                    Expanded(
                                      child: _ProfileQuickAction(
                                        icon: Icons.support_agent_rounded,
                                        label: 'Bantuan',
                                        onTap: _openHelp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppColors.radiusXl),
                          boxShadow: AppColors.shadowCard,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _ProfileSectionTitle('Akun kamu'),
                            _MenuTile(
                              icon: Icons.person_outline_rounded,
                              label: 'Edit Profil',
                              onTap: _handleEditProfile,
                            ),
                            _MenuTile(
                              icon: Icons.location_on_outlined,
                              label: 'Alamat Tersimpan',
                              onTap: _openAddresses,
                            ),
                            const SizedBox(height: 10),
                            const _ProfileSectionTitle('Aktivitas & layanan'),
                            _MenuTile(
                              icon: Icons.receipt_long_outlined,
                              label: 'Riwayat Pesanan',
                              badge: _orders.isNotEmpty ? '${_orders.length}' : null,
                              onTap: _openOrders,
                            ),
                            _MenuTile(
                              icon: Icons.notifications_none_rounded,
                              label: 'Informasi & Promo',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AnnouncementsScreen(),
                                ),
                              ),
                            ),
                            _MenuTile(
                              icon: Icons.insights_rounded,
                              label: 'Prediksi Permintaan (AI)',
                              badge: 'Demo',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AnalyticsScreen(),
                                ),
                              ),
                            ),
                            _MenuTile(
                              icon: Icons.help_outline_rounded,
                              label: 'Pusat Bantuan',
                              onTap: _openHelp,
                            ),
                            const SizedBox(height: 8),
                            _MenuTile(
                              icon: Icons.logout_rounded,
                              label: 'Keluar dari Akun',
                              color: AppColors.danger,
                              showChevron: false,
                              onTap: _handleLogout,
                            ),
                            const SizedBox(height: 8),
                            const Center(
                              child: Text('BlueCatch v1.0.0', style: AppTextStyles.caption),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _ProfileQuickAction extends StatelessWidget {
  final IconData icon;
  final String? value;
  final String label;
  final VoidCallback onTap;

  const _ProfileQuickAction({
    required this.icon,
    this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: Colors.white),
          if (value != null) ...[
            const SizedBox(height: 2),
            Text(
              value!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                fontFeatures: AppTextStyles.tabular,
              ),
            ),
          ],
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.84),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSectionTitle extends StatelessWidget {
  final String title;

  const _ProfileSectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textGrey,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final Color? color;
  final bool showChevron;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    this.badge,
    this.color,
    this.showChevron = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.textDark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppColors.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: tint,
                ),
              ),
            ),
            if (badge != null)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppColors.radiusPill),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTextStyles.tabular,
                  ),
                ),
              ),
            if (showChevron)
              const Icon(Icons.chevron_right_rounded, size: 19, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
