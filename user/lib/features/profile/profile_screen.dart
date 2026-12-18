import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../providers/mock_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with RouteAware {
  static const _green = Color(0xFF1A7A3C);
  static const _greenLight = Color(0xFFE8F5EE);
  static const _bg = Color(0xFFF5F6FA);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final email =
        FirebaseAuth.instance.currentUser?.email ??
        (provider.userEmail.isNotEmpty ? provider.userEmail : 'heru@email.com');

    return Scaffold(
      backgroundColor: context.watch<AppProvider>().isDarkMode
          ? AppColors.darkBackground
          : _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── AppBar ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                children: [
                  Text(
                    'MATERIALKU',
                    style: const TextStyle(
                      color: _green,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF374151),
                      size: 24,
                    ),
                    onPressed: () =>
                        Navigator.pushNamed(context, '/notifications'),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _green,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        provider.userName.isNotEmpty
                            ? provider.userName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Content ───────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Profile Card ──────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Avatar
                          Stack(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _greenLight,
                                  border: Border.all(
                                    color: _green.withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                                child: ClipOval(
                                  child: provider.userPhotoBytes != null
                                      ? Image.memory(
                                          provider.userPhotoBytes!,
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _buildInitial(provider),
                                        )
                                      : _buildInitial(provider),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: GestureDetector(
                                  onTap: () =>
                                      Navigator.pushNamed(
                                        context,
                                        '/edit-profile',
                                      ).then((saved) {
                                        setState(() {});
                                        if (saved == true && context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: const Text(
                                                'Profil berhasil diperbarui ✓',
                                              ),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              backgroundColor: const Color(
                                                0xFF16A34A,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                      }),
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: _green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.edit_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            provider.userName.isNotEmpty
                                ? provider.userName
                                : 'Pengguna',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Edit Profil button
                          GestureDetector(
                            onTap: () =>
                                Navigator.pushNamed(
                                  context,
                                  '/edit-profile',
                                ).then((saved) {
                                  setState(() {});
                                  if (saved == true && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Profil berhasil diperbarui ✓',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        backgroundColor: const Color(
                                          0xFF16A34A,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _greenLight,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: _green.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 16,
                                    color: _green,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Edit Profil',
                                    style: TextStyle(
                                      color: _green,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Status Pesanan ────────────────────────────
                    _buildOrderStatus(context),
                    const SizedBox(height: 20),

                    // ── Aktivitas ─────────────────────────────────
                    _sectionLabel('AKTIVITAS'),
                    const SizedBox(height: 8),
                    _menuCard([
                      _MenuRow(
                        Icons.receipt_long_outlined,
                        'Pesanan Saya',
                        () => Navigator.pushNamed(context, '/orders'),
                      ),
                      _MenuRow(
                        Icons.favorite_outline_rounded,
                        'Wishlist',
                        () => Navigator.pushNamed(context, '/wishlist'),
                      ),
                      _MenuRow(
                        Icons.location_on_outlined,
                        'Alamat',
                        () => Navigator.pushNamed(context, '/addresses'),
                      ),
                      _MenuRow(
                        Icons.credit_card_outlined,
                        'Metode Pembayaran',
                        () => Navigator.pushNamed(context, '/payment-methods'),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── Pengaturan ────────────────────────────────
                    _sectionLabel('PENGATURAN'),
                    const SizedBox(height: 8),
                    _menuCard([
                      _MenuRow(
                        Icons.notifications_outlined,
                        'Notifikasi',
                        () => Navigator.pushNamed(context, '/notifications'),
                      ),
                      _MenuRow(
                        Icons.shield_outlined,
                        'Keamanan',
                        () => Navigator.pushNamed(context, '/settings'),
                      ),
                      _MenuRow(
                        Icons.lock_outline_rounded,
                        'Privasi',
                        () => Navigator.pushNamed(context, '/settings'),
                      ),
                      _MenuRow(
                        Icons.language_outlined,
                        'Bahasa',
                        () {},
                        trailing: const Text(
                          'Indonesia',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── Bantuan ───────────────────────────────────
                    _sectionLabel('BANTUAN'),
                    const SizedBox(height: 8),
                    _menuCard([
                      _MenuRow(
                        Icons.help_outline_rounded,
                        'Pusat Bantuan',
                        () => Navigator.pushNamed(context, '/pusat-bantuan'),
                      ),
                      _MenuRow(
                        Icons.chat_outlined,
                        'Chat MATERIALKU',
                        () => Navigator.pushNamed(context, '/chat'),
                      ),
                      _MenuRow(Icons.store_outlined, 'Lokasi Toko', () {}),
                      _MenuRow(
                        Icons.info_outline_rounded,
                        'Tentang MATERIALKU',
                        () {},
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ── Keluar ────────────────────────────────────
                    GestureDetector(
                      onTap: () {
                        provider.logout();
                        Navigator.pushReplacementNamed(context, '/login');
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.logout_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Keluar',
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Status Pesanan ─────────────────────────────────────────────────────────
  Widget _buildOrderStatus(BuildContext context) {
    final orders = MockData.sampleOrders;
    final belumBayar = orders
        .where((o) => o.status == 'Menunggu Pembayaran')
        .length;
    final diproses = orders
        .where((o) => o.status == 'Diproses' || o.status == 'Dikemas')
        .length;
    final dikirim = orders.where((o) => o.status == 'Dikirim').length;
    final selesai = orders.where((o) => o.status == 'Selesai').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Status Pesanan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/orders'),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 13,
                    color: _green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _orderStatusItem(
                Icons.payment_outlined,
                'Belum\nBayar',
                belumBayar,
                const Color(0xFFEF4444),
              ),
              _orderStatusItem(
                Icons.inventory_outlined,
                'Diproses',
                diproses,
                const Color(0xFFF59E0B),
              ),
              _orderStatusItem(
                Icons.local_shipping_outlined,
                'Dikirim',
                dikirim,
                const Color(0xFF3B82F6),
              ),
              _orderStatusItem(
                Icons.check_circle_outline_rounded,
                'Selesai',
                selesai,
                const Color(0xFF22C55E),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _orderStatusItem(IconData icon, String label, int count, Color color) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            if (count > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF6B7280),
            height: 1.3,
          ),
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF9CA3AF),
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _menuCard(List<_MenuRow> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: rows.asMap().entries.map((e) {
          final i = e.key;
          final row = e.value;
          return Column(
            children: [
              GestureDetector(
                onTap: row.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _greenLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(row.icon, size: 18, color: _green),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          row.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      if (row.trailing != null) ...[
                        row.trailing!,
                        const SizedBox(width: 4),
                      ],
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: Color(0xFFD1D5DB),
                      ),
                    ],
                  ),
                ),
              ),
              if (i < rows.length - 1)
                const Divider(height: 1, indent: 62, endIndent: 0),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInitial(AppProvider provider) {
    return Container(
      width: 80,
      height: 80,
      color: _greenLight,
      child: Center(
        child: Text(
          provider.userName.isNotEmpty
              ? provider.userName[0].toUpperCase()
              : 'U',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: _green,
          ),
        ),
      ),
    );
  }
}

class _MenuRow {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  _MenuRow(this.icon, this.label, this.onTap, {this.trailing});
}
