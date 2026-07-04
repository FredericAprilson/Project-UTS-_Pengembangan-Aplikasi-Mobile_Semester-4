import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../widgets/product_card.dart';
import 'login_screen.dart';
import 'detail_screen.dart';
import 'orders_screen.dart';
import 'jual_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: AppTheme.mutedColor)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // tutup dialog dulu
              await context.read<AppStateData>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState   = context.watch<AppStateData>();
    final user       = appState.currentUser;
    final posted     = appState.postedProducts;
    final orderCount = appState.orders.length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (_, _) => [
          SliverToBoxAdapter(
              child: _buildHeader(user, posted.length, orderCount)),
        ],
        body: Column(
          children: [
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabCtrl,
                labelColor: AppTheme.primaryColor,
                unselectedLabelColor: AppTheme.mutedColor,
                indicatorColor: AppTheme.primaryColor,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppTheme.fontSM,
                  fontFamily: 'Poppins',
                ),
                tabs: const [
                  Tab(text: 'Barang Dijual'),
                  Tab(text: 'Pengaturan'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildMyProducts(posted),
                  _buildSettings(orderCount),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(UserData? user, int soldCount, int orderCount) {
    final name  = user?.name  ?? 'Pengguna TERMULATOR';
    final email = user?.email ?? 'pengguna@email.com';

    return Container(
      color: AppTheme.primaryColor,
      padding: const EdgeInsets.fromLTRB(16, 52, 16, 24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
            ),
            child: const Center(
                child: Text('👤', style: TextStyle(fontSize: 38))),
          ),
          const SizedBox(height: 12),
          Text(name,
              style: const TextStyle(
                  color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(email,
              style: const TextStyle(
                  color: Colors.white70, fontSize: AppTheme.fontSM)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statItem('$soldCount', 'Barang Dijual'),
              _dividerV(),
              _statItem('$orderCount', 'Pesanan'),
              _dividerV(),
              _statItem(soldCount > 0 ? '4.8' : '-', 'Rating'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(
                color: Colors.white70, fontSize: AppTheme.fontXS)),
      ],
    );
  }

  Widget _dividerV() =>
      Container(width: 1, height: 36, color: Colors.white.withValues(alpha: 0.3));

  Widget _buildMyProducts(List posted) {
    if (posted.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: const Center(
                  child: Text('🏪', style: TextStyle(fontSize: 48))),
            ),
            const SizedBox(height: 20),
            const Text('Belum Ada Barang Dijual',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textColor)),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Mau menjual sesuatu? Yuk mulai pasang iklan barangmu sekarang!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppTheme.mutedColor,
                    fontSize: AppTheme.fontSM,
                    height: 1.5),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const JualScreen()),
              ),
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Jual Barang Sekarang'),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: posted.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (ctx, i) {
        final p = posted[i];
        return ProductCard(
          product: p,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => DetailScreen(product: p)),
          ),
        );
      },
    );
  }

  Widget _buildSettings(int orderCount) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _settingGroup('Transaksi', [
          _settingItem(Icons.receipt_long_outlined, 'Pesanan Saya',
              badge: orderCount > 0 ? '$orderCount' : null,
              onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  )),
        ]),
        const SizedBox(height: 16),
        _settingGroup('Akun', [
          _settingItem(Icons.person_outline, 'Edit Profil', onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur edit profil akan segera hadir')));
          }),
          _settingItem(Icons.lock_outline, 'Ganti Password', onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Fitur ganti password akan segera hadir')));
          }),
          _settingItem(Icons.location_on_outlined, 'Alamat Saya', onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur alamat akan segera hadir')));
          }),
        ]),
        const SizedBox(height: 16),
        _settingGroup('Lainnya', [
          _settingItem(Icons.help_outline, 'Bantuan', onTap: () {}),
          _settingItem(Icons.info_outline, 'Tentang Aplikasi', onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'TERMULATOR',
              applicationVersion: '1.0.0',
              applicationLegalese: '© 2024 Kelompok TERMULATOR',
              children: const [
                SizedBox(height: 8),
                Text('Aplikasi marketplace barang bekas terpercaya.'),
              ],
            );
          }),
          _settingItem(Icons.logout, 'Keluar',
              color: Colors.red, onTap: _logout),
        ]),
      ],
    );
  }

  Widget _settingGroup(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: AppTheme.fontSM,
                fontWeight: FontWeight.w700,
                color: AppTheme.mutedColor)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _settingItem(IconData icon, String label,
      {Color? color, String? badge, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color ?? AppTheme.textColor, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontSize: AppTheme.fontMD,
                      color: color ?? AppTheme.textColor,
                      fontWeight: FontWeight.w500)),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(badge,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppTheme.fontXS,
                        fontWeight: FontWeight.w700)),
              ),
            if (color == null)
              const Icon(Icons.chevron_right,
                  color: AppTheme.mutedColor, size: 20),
          ],
        ),
      ),
    );
  }
}
