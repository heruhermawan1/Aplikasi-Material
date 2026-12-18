import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/auth_service_admin.dart';
import '../../core/theme/admin_theme.dart';
import '../../providers/admin_provider.dart';
import '../armada/armada_screen.dart';
import '../widgets/action_sheets.dart';
import '../widgets/store_sheets.dart';

// Alias agar bisa di-push sebagai route
class ArmadaScreenPage extends StatelessWidget {
  const ArmadaScreenPage({super.key});
  @override
  Widget build(BuildContext context) => const ArmadaScreen();
}

class AkunTokoScreen extends StatelessWidget {
  const AkunTokoScreen({super.key});

  static const _orange = Color(0xFFE85D04);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _blue = Color(0xFF2563EB);
  static const _bg = Color(0xFFF3F4F6);
  static const _border = Color(0xFFE5E7EB);

  static const _tarifArmada = ['Rp 120.000', 'Rp 80.000', 'Rp 25.000'];

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final standby = admin.armadas.where((a) => a.status == 'Standby').length;

    return Column(
      children: [
        // ── AppBar ──────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              const Text(
                'Pengaturan\nToko',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                  height: 1.2,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Depo\nUtama',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _orange,
                    height: 1.3,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AdminTheme.textPrimary,
                  size: 22,
                ),
                onPressed: () => showNotificationsSheet(context),
              ),
              GestureDetector(
                onTap: () {
                  context.read<AdminProvider>().saveStoreSettings();
                  snack(context, 'Setelan toko berhasil disimpan');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Simpan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Sync bar ────────────────────────────────────────────────────
        Container(
          color: const Color(0xFFECFDF5),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Row(
            children: [
              Icon(
                admin.storeOpen
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_off_rounded,
                size: 14,
                color: admin.storeOpen ? _green : _red,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  admin.storeOpen
                      ? 'Sinkronisasi Cloud Aktif · ${admin.products.length} SKU tersedia pembeli'
                      : 'Toko tutup · sinkronisasi katalog dijeda',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: admin.storeOpen ? _green : _red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  admin.storeOpen ? 'Terhubung' : 'Tutup',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Body ────────────────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: ColoredBox(
              color: _bg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),

                  // ── Profil Toko ────────────────────────────────────────
                  _card(
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: _orange,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              admin.storeName.isNotEmpty
                                  ? admin.storeName
                                        .substring(0, 2)
                                        .toUpperCase()
                                  : 'TB',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      admin.storeName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AdminTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: _blue,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Pemilik: ${admin.adminName.isNotEmpty ? admin.adminName : admin.storeOwner}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'ID · TB-88034-JKT',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _statPill(
                                    '${admin.products.length} SKU',
                                    'Katalog Aktif',
                                    Colors.black,
                                  ),
                                  const SizedBox(width: 8),
                                  _statPill(
                                    '$standby Armada',
                                    'Siap Muat',
                                    _orange,
                                  ),
                                  const SizedBox(width: 8),
                                  _statPill(
                                    '4.9/5',
                                    '125 ulasan',
                                    Colors.amber[700]!,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        _iconBtn(
                          Icons.edit_outlined,
                          () => showEditStoreProfileDialog(context),
                        ),
                      ],
                    ),
                  ),

                  _sectionHeader(
                    'Operasional & Lokasi',
                    'Edit',
                    onAction: () => showEditJamDialog(context),
                  ),

                  // ── Operasional ────────────────────────────────────────
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: (admin.storeOpen ? _green : _red)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                admin.storeOpen
                                    ? Icons.store_rounded
                                    : Icons.storefront_rounded,
                                size: 18,
                                color: admin.storeOpen ? _green : _red,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Status Operasional Toko',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AdminTheme.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    admin.storeOpen
                                        ? 'Buka · Menerima Pesanan & Mitra Muat'
                                        : 'Tutup · Pesanan baru ditahan',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: admin.storeOpen,
                              onChanged: (v) =>
                                  context.read<AdminProvider>().setStoreOpen(v),
                              activeThumbColor: _green,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Text(
                              'Jam Operasional Depo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[700],
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => showEditJamDialog(context),
                              child: const Text(
                                'Atur Jam',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _jamRow(
                          admin.bukaSetiapHari
                              ? 'Setiap Hari'
                              : 'Senin – Sabtu',
                          '${admin.jamBuka} – ${admin.jamTutup} WIB',
                          false,
                        ),
                        const SizedBox(height: 4),
                        _jamRow(
                          admin.bukaSetiapHari
                              ? 'Tanpa pengecualian'
                              : 'Minggu & Libur Nasional',
                          admin.bukaSetiapHari
                              ? '${admin.jamBuka} – ${admin.jamTutup} WIB'
                              : 'TUTUP (Off)',
                          !admin.bukaSetiapHari,
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: AdminTheme.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Alamat Logistik Utama',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => copyText(
                                context,
                                'Jl. Raya Bogor No. 2113, Blok 4B, Jakarta Timur',
                                'Alamat depo',
                              ),
                              child: _tagBadge('Salin'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        const SizedBox(height: 10),

                        Row(
                          children: [
                            const Icon(
                              Icons.radar_rounded,
                              size: 16,
                              color: _blue,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Geofence & Radius Muat\nGPS armada aktif radius ≤${admin.geofenceRadiusKm} km dari gerbang depo',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  height: 1.4,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => showGeofenceDialog(context),
                              child: _tagBadge(
                                '${admin.geofenceRadiusKm} km ⌄',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        const SizedBox(height: 10),

                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _green.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _green,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.chat_rounded,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'NOMOR WHATSAPP DEPO',
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AdminTheme.textSecondary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      admin.storeWhatsapp,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AdminTheme.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () => showWhatsappDialog(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _green,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Uji Chat',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  _sectionHeader(
                    'Logistik & Tarif Ritase Armada',
                    'Kelola Armada',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ArmadaScreenPage(),
                      ),
                    ),
                  ),

                  // ── Logistik ───────────────────────────────────────────
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _orange.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                size: 16,
                                color: _orange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Kebijakan Bebas Ongkir Proyek\nBebas ongkir transaksi min Rp 3.500.000 dengan batas radius max. 8 km dari titik logistik.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[700],
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        for (
                          var i = 0;
                          i < admin.armadas.length && i < 3;
                          i++
                        ) ...[
                          GestureDetector(
                            onTap: () => showArmadaSheet(context),
                            child: _armadaRow(
                              icon: i == 0
                                  ? Icons.fire_truck_outlined
                                  : (i == 1
                                        ? Icons.airport_shuttle_outlined
                                        : Icons.two_wheeler_rounded),
                              iconColor: i == 1
                                  ? _blue
                                  : (i == 2 ? Colors.grey[700]! : _orange),
                              name:
                                  '${admin.armadas[i].name} (${admin.armadas[i].plate})',
                              sub:
                                  'Supir: ${admin.armadas[i].driver} · Status ${admin.armadas[i].status}',
                              harga: _tarifArmada[i],
                              unit: '/rit',
                              badgeLabel: i == 1 ? 'Armada 1' : null,
                            ),
                          ),
                          if (i < 2)
                            const Divider(height: 20, color: Color(0xFFF3F4F6)),
                        ],
                      ],
                    ),
                  ),

                  _sectionHeader(
                    'Rekening & Kas Pembayaran',
                    '+',
                    onAction: () => showAddRekeningDialog(context),
                  ),

                  // ── Rekening ───────────────────────────────────────────
                  _card(
                    child: Column(
                      children: [
                        for (var i = 0; i < admin.rekenings.length; i++) ...[
                          _rekeningRow(
                            admin.rekenings[i].bank,
                            admin.rekenings[i].noRek,
                            admin.rekenings[i].active ? 'Aktif' : 'Nonaktif',
                            admin.rekenings[i].active ? _green : _red,
                            'a/n ${admin.rekenings[i].atasNama}',
                            onCopy: () => copyText(
                              context,
                              admin.rekenings[i].noRek,
                              'Nomor rekening ${admin.rekenings[i].bank}',
                            ),
                          ),
                          if (i < admin.rekenings.length - 1)
                            const Divider(height: 16, color: Color(0xFFF3F4F6)),
                        ],
                        const Divider(height: 16, color: Color(0xFFF3F4F6)),
                        Row(
                          children: [
                            _payMethod(
                              Icons.qr_code_rounded,
                              'QRIS Statis',
                              admin.qrisActive ? 'Aktif' : 'Nonaktif',
                              _green,
                              'GoPay Statis\nBCA QRIS',
                              switchValue: admin.qrisActive,
                              onToggle: (v) =>
                                  context.read<AdminProvider>().toggleQris(v),
                            ),
                            const SizedBox(width: 10),
                            _payMethod(
                              Icons.payments_outlined,
                              'COD / Bayar di Tempat',
                              admin.codActive ? 'Aktif' : 'Nonaktif',
                              _green,
                              'Khusus pelanggan tetap',
                              switchValue: admin.codActive,
                              onToggle: (v) =>
                                  context.read<AdminProvider>().toggleCod(v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  _sectionHeader('Konektivitas & Sistem Toko', ''),

                  // ── Konektivitas ───────────────────────────────────────
                  _card(
                    child: Column(
                      children: [
                        _konekRow(
                          icon: Icons.shopping_bag_outlined,
                          iconColor: _orange,
                          title: 'Sinkronisasi Cloud E-Commerce',
                          sub:
                              '${admin.products.length} SKU tersinkron real-time di aplikasi pembeli',
                          badgeLabel: admin.storeOpen ? 'Terhubung' : 'Dijeda',
                          badgeColor: admin.storeOpen ? _green : _red,
                        ),
                        const Divider(height: 14, color: Color(0xFFF3F4F6)),
                        _konekRow(
                          icon: Icons.gps_fixed_rounded,
                          iconColor: _blue,
                          title: 'Pelacakan Armada & GPS Kurir',
                          sub: '${admin.armadas.length} armada terhubung',
                          badgeLabel: 'Terhubung',
                          badgeColor: _green,
                        ),
                        const Divider(height: 14, color: Color(0xFFF3F4F6)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _dataBtn(
                              Icons.download_rounded,
                              'Ekspor\nData',
                              () => showExportDataDialog(context),
                            ),
                            _dataBtn(
                              Icons.upload_rounded,
                              'Cadangkan',
                              () => showBackupDialog(context),
                            ),
                            _dataBtn(
                              Icons.history_rounded,
                              'Audit Log',
                              () => showAuditLogSheet(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  _sectionHeader('Akun & Hak Akses Toko', ''),

                  // ── Hak akses ──────────────────────────────────────────
                  _card(
                    child: Column(
                      children: [
                        _accessRow(
                          icon: Icons.people_outline_rounded,
                          title: 'Manajemen Staf & Kasir Depo',
                          sub: '${admin.staff.length} Staf Terdaftar',
                          onTap: () => showStaffSheet(context),
                        ),
                        const Divider(height: 1, color: Color(0xFFF3F4F6)),
                        _accessRow(
                          icon: Icons.shield_outlined,
                          title: 'PIN Otorisasi & Keamanan',
                          sub: admin.pinOtorisasi.isEmpty
                              ? 'Belum diatur · diperlukan untuk refund & klaim bon'
                              : 'Aktif · dipakai untuk refund & klaim bon',
                          onTap: () => showPinDialog(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ── Logout ────────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _confirmLogout(context, admin),
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text(
                          'Keluar dari Akun Pengelola',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Versi Aplikasi: 2.4 · TB · Toko Bangunan Tunas Harapan\nSyarat dan Kebijakan tersedia pada mobile & admin app',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, AdminProvider admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun pengelola?'),
        content: const Text(
          'Sesi operasional depo akan ditutup di perangkat ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await AdminAuthService.signOut();
    admin.logout();
    if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  Widget _card({required Widget child}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _sectionHeader(String title, String action, {VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AdminTheme.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          const Spacer(),
          if (action.isNotEmpty)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action,
                style: const TextStyle(
                  fontSize: 11,
                  color: _orange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statPill(String val, String sub, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          val,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(sub, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
      ],
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AdminTheme.textSecondary),
      ),
    );
  }

  Widget _tagBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AdminTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _jamRow(String hari, String jam, bool tutup) {
    return Row(
      children: [
        Expanded(
          child: Text(
            hari,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ),
        Text(
          jam,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: tutup ? _red : AdminTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _armadaRow({
    required IconData icon,
    required Color iconColor,
    required String name,
    required String sub,
    required String harga,
    required String unit,
    String? badgeLabel,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (badgeLabel != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badgeLabel,
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: _blue,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                sub,
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              harga,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AdminTheme.textPrimary,
              ),
            ),
            Text(unit, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
          ],
        ),
      ],
    );
  }

  Widget _rekeningRow(
    String bank,
    String noRek,
    String? statusLabel,
    Color? statusColor,
    String sub, {
    VoidCallback? onCopy,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              bank,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      noRek,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (statusLabel != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: (statusColor ?? Colors.grey).withValues(
                          alpha: 0.12,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: statusColor ?? Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                sub,
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        _iconBtn(Icons.copy_outlined, onCopy ?? () {}),
      ],
    );
  }

  Widget _payMethod(
    IconData icon,
    String label,
    String? status,
    Color? color,
    String sub, {
    bool? switchValue,
    ValueChanged<bool>? onToggle,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AdminTheme.textSecondary),
                const Spacer(),
                if (switchValue != null && onToggle != null)
                  Switch(
                    value: switchValue,
                    onChanged: onToggle,
                    activeThumbColor: color ?? _green,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
            Text(sub, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  Widget _konekRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String sub,
    required String badgeLabel,
    required Color badgeColor,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Text(
                sub,
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badgeLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _dataBtn(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: AdminTheme.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: AdminTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accessRow({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: AdminTheme.textSecondary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    sub,
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AdminTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
