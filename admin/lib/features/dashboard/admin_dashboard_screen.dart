import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/auth_service_admin.dart';
import '../../core/theme/admin_theme.dart';
import '../../models/order.dart';
import '../../models/product.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';
import '../widgets/store_sheets.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // ── Warna pinned ──────────────────────────────────────────────────────────
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _blue = Color(0xFF2563EB);
  static const _amber = Color(0xFFD97706);
  static const _purple = Color(0xFF7C3AED);
  static const _orange = Color(0xFFE85D04);

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return SingleChildScrollView(
      child: Column(
        children: [
          // ── AppBar custom ───────────────────────────────────────────────
          _buildAppBar(context, admin),

          // ── Omzet card ──────────────────────────────────────────────────
          _buildOmzetCard(context, admin),

          const SizedBox(height: 14),

          // ── Aksi Cepat ──────────────────────────────────────────────────
          _buildSection(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Aksi Cepat Operasional',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Shortcut Toko',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _quickBtn(
                      Icons.point_of_sale_rounded,
                      'Kasir POS',
                      'Note Jual',
                      _orange,
                      onTap: () => showPosSheet(context),
                    ),
                    const SizedBox(width: 10),
                    _quickBtn(
                      Icons.inventory_2_outlined,
                      'Stok Masuk',
                      'Dari Supplier',
                      _green,
                      onTap: () => showStokMasukSheet(context),
                    ),
                    const SizedBox(width: 10),
                    _quickBtn(
                      Icons.local_shipping_rounded,
                      'Lacak Armada',
                      'GPS Driver',
                      _blue,
                      onTap: () => showArmadaSheet(context),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Row 2
                Row(
                  children: [
                    _quickBtn(
                      Icons.receipt_long_outlined,
                      'Catat Bon',
                      'Hutang Proyek',
                      const Color(0xFF111827),
                      onTap: () => showBonSheet(context),
                    ),
                    const SizedBox(width: 10),
                    _quickBtn(
                      Icons.request_quote_outlined,
                      'Pengeluaran',
                      'BBM & Kuli',
                      _red,
                      onTap: () => showExpenseSheet(context),
                    ),
                    const SizedBox(width: 10),
                    _quickBtn(
                      Icons.description_outlined,
                      'Surat Jalan',
                      'Cetak S/J Resmi',
                      _purple,
                      onTap: () => showSuratJalanSheet(context),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Peringatan Stok Kritis ──────────────────────────────────────
          _buildRestockSection(context, admin),

          const SizedBox(height: 14),

          // ── Status Armada & Pengiriman ──────────────────────────────────
          _buildArmadaSection(context, admin),

          const SizedBox(height: 14),

          // ── Faktur & Pengiriman Hari Ini ────────────────────────────────
          _buildFakturSection(context, admin),

          const SizedBox(height: 14),

          // ── Footer sync ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_done_rounded,
                  size: 14,
                  color: Colors.grey[400],
                ),
                const SizedBox(width: 6),
                Text(
                  'Cloud POS & Depo Synchronized',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
                const SizedBox(width: 10),
                Text(
                  'TB-SAM v2.2.0',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ── AppBar ───────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context, AdminProvider admin) {
    final unread = admin.unreadNotificationCount;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          // Avatar
          GestureDetector(
            onTap: () => showEditStoreProfileDialog(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _orange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  admin.storeName.isNotEmpty
                      ? admin.storeName.substring(0, 2).toUpperCase()
                      : 'TB',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Toko info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        admin.storeName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: admin.storeOpen ? _green : Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        admin.storeOpen ? 'ONLINE' : 'TUTUP',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'Enterprise Merchant',
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: _orange.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Gudang Utama',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: _orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Bell
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AdminTheme.textPrimary,
                  size: 22,
                ),
                onPressed: () => showNotificationsSheet(context),
              ),
              if (unread > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          // Foto profil → konfirmasi keluar
          GestureDetector(
            onTap: () => _confirmLogout(context, admin),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFE5E7EB),
              child: Text(
                admin.adminName.isNotEmpty
                    ? admin.adminName.substring(0, 1).toUpperCase()
                    : 'A',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AdminProvider admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari sesi admin?'),
        content: const Text(
          'Anda akan diminta login kembali untuk mengakses operasional depo.',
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

  // ── Omzet card ────────────────────────────────────────────────────────────
  Widget _buildOmzetCard(BuildContext context, AdminProvider admin) {
    final omzet = admin.omzetTotal;
    final kasMasuk = omzet * 2 / 3;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL OMZET OPERASIONAL AKTIF',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[500],
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fmtRp(omzet),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      size: 13,
                      color: _green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${admin.transaksiCount} transaksi',
                      style: const TextStyle(
                        color: _green,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _omzetStat(
                  'Penjualan',
                  '${admin.transaksiCount} Transaksi',
                  'Semua channel aktif',
                  Icons.receipt_rounded,
                  _orange,
                  onTap: () => _showOrderSummary(context, admin),
                ),
              ),
              Container(width: 1, height: 42, color: const Color(0xFFF3F4F6)),
              Expanded(
                child: _omzetStat(
                  'Kas Masuk',
                  fmtRp(kasMasuk),
                  'Tunai & Transfer',
                  Icons.account_balance_wallet_outlined,
                  _green,
                  onTap: () => _showPaymentSummary(context, admin),
                ),
              ),
              Container(width: 1, height: 42, color: const Color(0xFFF3F4F6)),
              Expanded(
                child: _omzetStat(
                  'Bon Mondor',
                  fmtRp(admin.bonTotal),
                  'Jatuh Tempo',
                  Icons.warning_outlined,
                  _red,
                  onTap: () => _showBonSummary(context, admin),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showOrderSummary(BuildContext context, AdminProvider admin) {
    final text = admin.orders
        .where((o) => o.status != 'Batal')
        .map((o) => '${o.no} · ${o.customer} · ${o.status} · ${fmtRp(o.total)}')
        .join('\n');
    _infoDialog(
      context,
      'Rincian Penjualan Aktif',
      text.isEmpty ? 'Belum ada transaksi.' : text,
    );
  }

  void _showPaymentSummary(BuildContext context, AdminProvider admin) {
    final byMethod = <String, double>{};
    for (final o in admin.orders.where((o) => o.status != 'Batal')) {
      byMethod[o.payment] = (byMethod[o.payment] ?? 0) + o.total;
    }
    final text = byMethod.entries
        .map((e) => '${e.key}: ${fmtRp(e.value)}')
        .join('\n');
    _infoDialog(context, 'Ringkasan Kas Masuk', text);
  }

  void _showBonSummary(BuildContext context, AdminProvider admin) {
    final text = admin.bons
        .map((b) => '${b.customer} · ${fmtRp(b.amount)} · tempo ${b.dueDate}')
        .join('\n');
    _infoDialog(
      context,
      'Daftar Bon Aktif',
      text.isEmpty ? 'Belum ada bon.' : text,
    );
  }

  Future<void> _infoDialog(BuildContext context, String title, String body) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 15)),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(fontSize: 12, height: 1.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _omzetStat(
    String title,
    String value,
    String sub,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(sub, style: TextStyle(fontSize: 9, color: Colors.grey[400])),
          ],
        ),
      ),
    );
  }

  // ── Quick action button ───────────────────────────────────────────────────
  Widget _quickBtn(
    IconData icon,
    String label,
    String sub,
    Color color, {
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 9, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section peringatan stok kritis (dinamis dari provider) ────────────────
  Widget _buildRestockSection(BuildContext context, AdminProvider admin) {
    final kritis = admin.criticalProducts;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: _amber,
                  size: 18,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Peringatan Stok Kritis Gudang',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kritis.isEmpty ? _green : _red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${kritis.length} Material',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (kritis.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(12),
                ),
                border: Border(
                  left: BorderSide(color: Color(0xFFFED7AA)),
                  right: BorderSide(color: Color(0xFFFED7AA)),
                  bottom: BorderSide(color: Color(0xFFFED7AA)),
                ),
              ),
              child: Text(
                'Semua stok dalam batas aman. Tidak ada material kritis.',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            )
          else
            ...kritis.asMap().entries.map(
              (e) => _restockItem(
                product: e.value,
                isLast: e.key == kritis.length - 1,
                context: context,
              ),
            ),
        ],
      ),
    );
  }

  Widget _restockItem({
    required Product product,
    required bool isLast,
    required BuildContext context,
  }) {
    final btnLabel = product.isRit ? 'Pesan Rit' : 'Pesan Pabrik';
    final infoSuffix =
        ' • Min. batas aman ${product.minBuffer} ${product.unit}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(12))
            : BorderRadius.zero,
        border: Border(
          left: const BorderSide(color: Color(0xFFFED7AA)),
          right: const BorderSide(color: Color(0xFFFED7AA)),
          bottom: BorderSide(
            color: isLast ? const Color(0xFFFED7AA) : const Color(0xFFF3F4F6),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        children: [
                          const TextSpan(text: 'Sisa '),
                          TextSpan(
                            text: '${product.stok} ${product.unit}',
                            style: const TextStyle(
                              color: _red,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(text: infoSuffix),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => showPoSheet(context, product),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    btnLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (product.stok / (product.minBuffer ?? 1)).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: const AlwaysStoppedAnimation<Color>(_red),
            ),
          ),
        ],
      ),
    );
  }

  // ── Armada section (dinamis dari provider) ────────────────────────────────
  Widget _buildArmadaSection(BuildContext context, AdminProvider admin) {
    final armadas = admin.armadas.take(4).toList();
    AdminOrder? rute;
    for (final o in admin.orders) {
      if (o.status == 'Dikirim' || o.status == 'Dalam Rute') {
        rute = o;
        break;
      }
    }
    final armadaLabel = rute?.armada ?? '';
    final armadaRute = rute != null
        ? admin.armadas.firstWhere(
            (a) =>
                armadaLabel.contains(a.plate) || armadaLabel.contains(a.name),
            orElse: () => admin.armadas.first,
          )
        : null;

    return _buildSection(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.local_shipping_outlined,
                  size: 16,
                  color: _blue,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Status Armada & Pengiriman',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${admin.armadas.length} Unit Terdaftar',
                  style: const TextStyle(
                    color: _blue,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < armadas.length; row += 2) ...[
            Row(
              children: [
                Expanded(
                  child: _armadaCard(
                    armadas[row].name,
                    armadas[row].plate,
                    armadas[row].status,
                    armadas[row].status == 'Kirim' ? _blue : _green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: row + 1 < armadas.length
                      ? _armadaCard(
                          armadas[row + 1].name,
                          armadas[row + 1].plate,
                          armadas[row + 1].status,
                          armadas[row + 1].status == 'Kirim' ? _blue : _green,
                        )
                      : const SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),

          // Rute aktif
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _blue.withValues(alpha: 0.2)),
            ),
            child: rute == null
                ? Text(
                    'Tidak ada pengiriman berjalan. Semua armada standby di depo.',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.navigation_rounded,
                            size: 14,
                            color: _blue,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Kirim ${rute.customer} (${rute.no}) · ${rute.status}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Supir: ${armadaRute?.driver ?? "-"} • ${armadaRute?.phone ?? "-"}',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      Text(
                        'Tujuan: ${rute.location}',
                        style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            admin.callDriver(armadaRute?.plate ?? '');
                            copyText(
                              context,
                              armadaRute?.phone ?? '',
                              'Nomor supir',
                            );
                          },
                          icon: const Icon(Icons.phone_rounded, size: 14),
                          label: const Text(
                            'Hubungi',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _armadaCard(
    String name,
    String plate,
    String status,
    Color statusColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                Text(
                  plate,
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Faktur section (dinamis dari provider) ────────────────────────────────
  Widget _buildFakturSection(BuildContext context, AdminProvider admin) {
    final siapMuatList = admin.orders
        .where((o) => o.status == 'Siap Muat')
        .toList();
    final ruteList = admin.orders
        .where((o) => o.status == 'Dalam Rute' || o.status == 'Dikirim')
        .toList();
    final aktif = [...siapMuatList, ...ruteList];
    final fallback = admin.orders.where((o) => o.status != 'Batal').toList();
    final faktur = aktif.isNotEmpty ? aktif : fallback.take(2).toList();

    return _buildSection(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'FAKTUR & PENGIRIMAN TERBARU',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.circle, size: 7, color: _green),
                  const SizedBox(width: 4),
                  Text(
                    'Live Dispatch',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _green.withValues(alpha: 1),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (faktur.isEmpty)
            Text(
              'Belum ada faktur aktif hari ini.',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            )
          else
            ...faktur.asMap().entries.map(
              (e) => Padding(
                padding: EdgeInsets.only(
                  bottom: e.key == faktur.length - 1 ? 0 : 10,
                ),
                child: _fakturCard(order: e.value, context: context),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fakturCard({
    required AdminOrder order,
    required BuildContext context,
  }) {
    final siapMuat = order.status == 'Siap Muat' || order.status == 'Menunggu';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.no,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                order.timeLabel,
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: order.statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: order.statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.customer,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textPrimary,
            ),
          ),
          Text(
            order.customerDesc,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
          const SizedBox(height: 4),
          Text(
            order.items,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
          if (order.armada != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 12,
                  color: _blue,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Kurir: ${order.armada}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: _blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            order.location,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fmtRp(order.total),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => siapMuat
                    ? showAssignArmadaSheet(context, order.no)
                    : showTrackingDialog(context, order),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: siapMuat ? _orange : _blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    siapMuat
                        ? (order.armada == null ? 'Pilih Kurir' : 'Ganti Kurir')
                        : 'Lacak GPS',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section wrapper ────────────────────────────────────────────────────────
  Widget _buildSection({required Widget child, required EdgeInsets padding}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: child,
    );
  }
}
