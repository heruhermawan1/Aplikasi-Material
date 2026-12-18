import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/admin_theme.dart';
import '../../models/armada_driver.dart';
import '../../providers/admin_provider.dart';
import '../../providers/armada_provider.dart';
import '../widgets/action_sheets.dart';

// ── Warna ──────────────────────────────────────────────────────────────────
const _orange = Color(0xFFE85D04);
const _green = Color(0xFF16A34A);
const _red = Color(0xFFDC2626);
const _blue = Color(0xFF2563EB);
const _amber = Color(0xFFD97706);
const _bg = Color(0xFFF3F4F6);
const _border = Color(0xFFE5E7EB);

class ArmadaScreen extends StatefulWidget {
  const ArmadaScreen({super.key});
  @override
  State<ArmadaScreen> createState() => _ArmadaScreenState();
}

class _ArmadaScreenState extends State<ArmadaScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static const _tabs = ['Semua', 'Sedang Kirim', 'Standby', 'Perawatan'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ap = context.watch<ArmadaProvider>();
    final drivers = ap.drivers;

    final kirimCount = drivers
        .where((d) => d.status == DriverStatus.kirim)
        .length;
    final standbyCount = drivers
        .where((d) => d.status == DriverStatus.standby)
        .length;
    final servisCount = drivers
        .where((d) => d.status == DriverStatus.servis)
        .length;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // ── App bar ──────────────────────────────────────────────────
          Container(
            color: Colors.white,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Row(
                      children: [
                        // Back arrow for use inside shell (pop sheet) or standalone
                        GestureDetector(
                          onTap: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                          child: const Icon(
                            Icons.arrow_back_rounded,
                            color: AdminTheme.textPrimary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Manajemen Armada',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AdminTheme.textPrimary,
                                ),
                              ),
                              Text(
                                'Bangunan Tunas Harapan • Depo Pusat',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.search_rounded,
                            color: AdminTheme.textPrimary,
                            size: 22,
                          ),
                          onPressed: () => _showSearchDialog(context, ap),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: AdminTheme.textPrimary,
                            size: 22,
                          ),
                          onPressed: () => _showFilterSheet(context),
                        ),
                      ],
                    ),
                  ),

                  // GPS badge
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: _green,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'GPS Live Tracking Aktif',
                          style: const TextStyle(
                            fontSize: 11,
                            color: _green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' · ${ap.lastUpdateLabel}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.wifi_tethering_rounded,
                                size: 10,
                                color: _orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Depo 100% Online',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: _orange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Stat chips ───────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: Row(
                      children: [
                        _statChip(
                          'TOTAL',
                          '${drivers.length}',
                          'Armada',
                          Colors.black,
                        ),
                        const SizedBox(width: 8),
                        _statChip('KIRIM', '$kirimCount', 'On-route', _blue),
                        const SizedBox(width: 8),
                        _statChip('SIAP', '$standbyCount', 'Standby', _green),
                        const SizedBox(width: 8),
                        _statChip('SERVIS', '$servisCount', 'Bengkel', _amber),
                      ],
                    ),
                  ),

                  // ── Action buttons ───────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showTambahArmadaSheet(context),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text(
                              '+ Tambah Armada',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () => _showRekapSheet(context, ap),
                          icon: const Icon(
                            Icons.description_outlined,
                            size: 14,
                          ),
                          label: const Text(
                            'Rekap Surat Jalan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _border),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── TabBar ───────────────────────────────────────────
                  TabBar(
                    controller: _tabCtrl,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [
                      Tab(text: '${_tabs[0]} (${drivers.length})'),
                      Tab(text: '${_tabs[1]} ($kirimCount)'),
                      Tab(text: '${_tabs[2]} ($standbyCount)'),
                      Tab(text: '${_tabs[3]} ($servisCount)'),
                    ],
                    labelColor: _orange,
                    unselectedLabelColor: AdminTheme.textSecondary,
                    indicatorColor: _orange,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── List ─────────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: _tabs.asMap().entries.map((e) {
                final idx = e.key;
                List<DriverData> list;
                switch (idx) {
                  case 1:
                    list = drivers
                        .where((d) => d.status == DriverStatus.kirim)
                        .toList();
                  case 2:
                    list = drivers
                        .where((d) => d.status == DriverStatus.standby)
                        .toList();
                  case 3:
                    list = drivers
                        .where((d) => d.status == DriverStatus.servis)
                        .toList();
                  default:
                    list = drivers;
                }

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Tidak ada armada',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 100),
                  itemCount: list.length,
                  separatorBuilder: (context, i) => const SizedBox(height: 10),
                  itemBuilder: (ctx, i) => _DriverCard(driver: list[i]),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stat chip ─────────────────────────────────────────────────────────────
  Widget _statChip(String label, String value, String sub, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: color,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: color,
                height: 1.1,
              ),
            ),
            Text(sub, style: TextStyle(fontSize: 9, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  // ── Sheets ────────────────────────────────────────────────────────────────
  Future<void> _showSearchDialog(
    BuildContext context,
    ArmadaProvider ap,
  ) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cari Supir / Plat Nomor'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: sheetInput(hint: 'cth: Satria / B 9042 KCA'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _orange),
            onPressed: () {
              Navigator.pop(ctx);
              final q = ctrl.text.trim().toLowerCase();
              final found = ap.drivers.where(
                (d) =>
                    d.name.toLowerCase().contains(q) ||
                    d.platNomor.toLowerCase().contains(q),
              );
              snack(
                context,
                found.isEmpty
                    ? 'Tidak ditemukan: ${ctrl.text}'
                    : 'Ditemukan: ${found.map((d) => d.name).join(', ')}',
              );
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilterSheet(BuildContext context) async {
    await openSheet(
      context,
      title: 'Filter & Urutan Armada',
      icon: Icons.tune_rounded,
      color: const Color(0xFF111827),
      child: Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.sort_rounded),
            title: const Text('Urutkan: Status aktif dulu'),
            onTap: () {
              Navigator.pop(context);
              snack(context, 'Diurutkan berdasarkan status');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.star_rounded, color: _amber),
            title: const Text('Urutkan: Rating tertinggi'),
            onTap: () {
              Navigator.pop(context);
              snack(context, 'Diurutkan berdasarkan rating');
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.local_shipping_rounded, color: _blue),
            title: const Text('Filter: Hanya Kirim'),
            onTap: () {
              _tabCtrl.animateTo(1);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showTambahArmadaSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final platCtrl = TextEditingController();
    final kendaraanCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    await openSheet(
      context,
      title: 'Tambah Armada Baru',
      icon: Icons.local_shipping_rounded,
      color: _orange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Nama Supir'),
          TextField(
            controller: nameCtrl,
            decoration: sheetInput(hint: 'cth: Pak Surya'),
          ),
          const SizedBox(height: 12),
          fieldLabel('Plat Nomor'),
          TextField(
            controller: platCtrl,
            decoration: sheetInput(hint: 'cth: B 9999 XYZ'),
          ),
          const SizedBox(height: 12),
          fieldLabel('Kendaraan'),
          TextField(
            controller: kendaraanCtrl,
            decoration: sheetInput(hint: 'cth: Truk Canter / GranMax / Viar'),
          ),
          const SizedBox(height: 12),
          fieldLabel('Nomor HP'),
          TextField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: sheetInput(hint: '0812-xxxx-xxxx'),
          ),
          const SizedBox(height: 16),
          primaryBtn('Daftarkan Armada', () {
            if (nameCtrl.text.trim().isEmpty || platCtrl.text.trim().isEmpty) {
              snack(context, 'Nama supir dan plat nomor wajib diisi');
              return;
            }
            context.read<ArmadaProvider>().addDriver(
              name: nameCtrl.text.trim(),
              platNomor: platCtrl.text.trim().toUpperCase(),
              kendaraan: kendaraanCtrl.text.trim().isEmpty
                  ? 'Kendaraan'
                  : kendaraanCtrl.text.trim(),
              phone: phoneCtrl.text.trim(),
            );
            Navigator.pop(context);
            snack(
              context,
              'Armada ${nameCtrl.text.trim()} (${platCtrl.text.trim().toUpperCase()}) didaftarkan',
            );
          }),
        ],
      ),
    );
  }

  Future<void> _showRekapSheet(BuildContext context, ArmadaProvider ap) async {
    await openSheet(
      context,
      title: 'Rekap Surat Jalan Hari Ini',
      icon: Icons.description_outlined,
      color: const Color(0xFF111827),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...ap.drivers
              .where((d) => d.doNumber != null)
              .map(
                (d) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      _AvatarWidget(driver: d, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${d.name} · ${d.platNomor}\nDO: ${d.doNumber ?? "-"} · ${d.statusLabel}',
                          style: const TextStyle(fontSize: 12, height: 1.5),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: d.statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          d.statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: d.statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (ap.drivers.where((d) => d.doNumber != null).isEmpty)
            Text(
              'Belum ada surat jalan aktif hari ini.',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          const SizedBox(height: 14),
          primaryBtn('Salin Rekap ke Clipboard', () {
            final text = ap.drivers
                .where((d) => d.doNumber != null)
                .map(
                  (d) =>
                      '${d.name} | ${d.platNomor} | DO: ${d.doNumber} | ${d.statusLabel}',
                )
                .join('\n');
            Navigator.pop(context);
            copyText(
              context,
              text.isEmpty ? '(kosong)' : text,
              'Rekap surat jalan',
            );
          }, color: const Color(0xFF111827)),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// Kartu driver
// ════════════════════════════════════════════════════════════════════════════
class _DriverCard extends StatelessWidget {
  final DriverData driver;
  const _DriverCard({required this.driver});

  @override
  Widget build(BuildContext context) {
    switch (driver.status) {
      case DriverStatus.kirim:
        return _buildKirimCard(context);
      case DriverStatus.standby:
        return _buildStandbyCard(context);
      case DriverStatus.servis:
        return _buildServisCard(context);
    }
  }

  // ── Kartu status Kirim ────────────────────────────────────────────────────
  Widget _buildKirimCard(BuildContext context) {
    return _CardShell(
      driver: driver,
      child: Column(
        children: [
          // Header driver
          _DriverHeader(driver: driver),
          const SizedBox(height: 10),

          // Plat + kendaraan + DO
          _PlatRow(driver: driver),
          const SizedBox(height: 10),

          // Tujuan
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Tujuan:',
            value: driver.tujuan ?? '-',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            icon: Icons.schedule_rounded,
            label: 'Estimasi Tiba (ETA):',
            value: driver.eta ?? '-',
          ),
          const SizedBox(height: 8),

          // Muatan progress
          if (driver.muatanTon != null) ...[
            _MuatanBar(driver: driver),
            const SizedBox(height: 10),
          ],

          // Tombol
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.read<ArmadaProvider>().callDriver(driver.id);
                    snack(context, 'Membuka rute GPS: ${driver.name}');
                  },
                  icon: const Icon(Icons.navigation_rounded, size: 14),
                  label: const Text(
                    'Lacak Rute GPS',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<ArmadaProvider>().callDriver(driver.id);
                    copyText(context, driver.phone, 'Nomor ${driver.name}');
                  },
                  icon: const Icon(Icons.phone_rounded, size: 14),
                  label: const Text(
                    'Hubungi Driver',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Kartu status Standby ─────────────────────────────────────────────────
  Widget _buildStandbyCard(BuildContext context) {
    return _CardShell(
      driver: driver,
      child: Column(
        children: [
          _DriverHeader(driver: driver),
          const SizedBox(height: 10),
          _PlatRow(driver: driver),
          const SizedBox(height: 8),

          _InfoRow(
            icon: Icons.anchor_rounded,
            label: 'Posisi Dermaga:',
            value: driver.lokasi ?? 'Dermaga Muat Gudang A',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            icon: Icons.inventory_2_outlined,
            label: 'Kapasitas Maksimal:',
            value: driver.kapasitasMax ?? '8.0 Ton (Gross)',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            icon: Icons.check_circle_outline_rounded,
            label: 'Kesiapan:',
            value: driver.kesiapan ?? 'Tersedia muatan tonase besar',
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showDetailSheet(context),
                  icon: const Icon(Icons.info_outline_rounded, size: 14),
                  label: const Text(
                    'Detail',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showTugaskanSheet(context),
                  icon: const Icon(Icons.assignment_rounded, size: 14),
                  label: const Text(
                    'Tugaskan Surat Jalan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Kartu status Servis ──────────────────────────────────────────────────
  Widget _buildServisCard(BuildContext context) {
    return _CardShell(
      driver: driver,
      child: Column(
        children: [
          _DriverHeader(driver: driver),
          const SizedBox(height: 10),
          _PlatRow(driver: driver),
          const SizedBox(height: 8),

          _InfoRow(
            icon: Icons.build_outlined,
            label: 'Pekerjaan:',
            value: driver.servisPekerjaan ?? 'Servis Rutin',
          ),
          const SizedBox(height: 4),
          _InfoRow(
            icon: Icons.event_rounded,
            label: 'Estimasi Selesai:',
            value: driver.servisSelesai ?? '-',
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRiwayatServis(context),
                  icon: const Icon(Icons.history_rounded, size: 14),
                  label: const Text(
                    'Riwayat Servis',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<ArmadaProvider>().setDriverStatus(
                      driver.id,
                      DriverStatus.standby,
                    );
                    snack(
                      context,
                      '${driver.name} kembali standby · siap muat!',
                    );
                  },
                  icon: const Icon(Icons.check_circle_rounded, size: 14),
                  label: const Text(
                    'Aktifkan Kembali',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Sub-sheets ────────────────────────────────────────────────────────────
  Future<void> _showDetailSheet(BuildContext context) {
    return openSheet(
      context,
      title: 'Detail Armada – ${driver.name}',
      icon: Icons.local_shipping_outlined,
      color: _blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _AvatarWidget(driver: driver, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      driver.kendaraan,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      driver.platNomor,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      driver.phone,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (driver.simClass != null) _detailRow('SIM', driver.simClass!),
          if (driver.drv != null) _detailRow('Kode DRV', driver.drv!),
          if (driver.ratingStr != null) _detailRow('Rating', driver.ratingStr!),
          _detailRow('Status', driver.statusLabel),
          _detailRow('Kapasitas', driver.kapasitasMax ?? '-'),
          if (driver.lokasi != null) _detailRow('Lokasi', driver.lokasi!),
          const SizedBox(height: 14),
          primaryBtn('Hubungi (Salin Nomor)', () {
            Navigator.pop(context);
            copyText(context, driver.phone, 'Nomor ${driver.name}');
          }, color: _green),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTugaskanSheet(BuildContext context) {
    return openSheet(
      context,
      title: 'Tugaskan Surat Jalan',
      icon: Icons.assignment_rounded,
      color: _orange,
      child: Consumer<AdminProvider>(
        builder: (context, admin, _) {
          final orders = admin.orders
              .where((o) => o.status == 'Menunggu' || o.status == 'Siap Muat')
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih pesanan untuk ditugaskan ke ${driver.name} (${driver.platNomor})',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 10),
              ...orders.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () {
                      admin.assignArmada(
                        o.no,
                        '${driver.name} (${driver.platNomor})',
                      );
                      context.read<ArmadaProvider>().setDriverStatus(
                        driver.id,
                        DriverStatus.kirim,
                      );
                      Navigator.pop(context);
                      snack(
                        context,
                        'Pesanan ${o.no} → ${driver.name} (${driver.platNomor})',
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${o.no} · ${o.customer}\n${o.items}',
                              style: const TextStyle(fontSize: 12, height: 1.5),
                            ),
                          ),
                          Text(
                            fmtRp(o.total),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (orders.isEmpty)
                Text(
                  'Tidak ada pesanan menunggu penugasan.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showRiwayatServis(BuildContext context) {
    final logs = driver.servisLogs.isEmpty
        ? ['Belum ada riwayat servis tercatat.']
        : driver.servisLogs;
    return openSheet(
      context,
      title: 'Riwayat Servis – ${driver.name}',
      icon: Icons.build_outlined,
      color: _amber,
      child: Column(
        children: logs
            .map(
              (l) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.build_circle_outlined,
                      size: 16,
                      color: _amber,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l,
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Shell kartu ──────────────────────────────────────────────────────────────
class _CardShell extends StatelessWidget {
  final DriverData driver;
  final Widget child;
  const _CardShell({required this.driver, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── Header driver ─────────────────────────────────────────────────────────────
class _DriverHeader extends StatelessWidget {
  final DriverData driver;
  const _DriverHeader({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Foto
        _AvatarWidget(driver: driver, size: 56),
        const SizedBox(width: 12),

        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driver.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Row(
                children: [
                  if (driver.ratingVal != null) ...[
                    const Icon(
                      Icons.star_rounded,
                      size: 12,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      driver.ratingStr ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (driver.drv != null)
                    Text(
                      driver.drv!,
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  if (driver.simClass != null) ...[
                    Text(
                      ' · ${driver.simClass!}',
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                  if (driver.speedKmh != null) ...[
                    Text(
                      ' · ${driver.speedKmh} km/h',
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        // Status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: driver.statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            driver.statusLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: driver.statusColor,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Plat nomor row ────────────────────────────────────────────────────────────
class _PlatRow extends StatelessWidget {
  final DriverData driver;
  const _PlatRow({required this.driver});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            driver.platNomor,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            driver.kendaraan,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (driver.doNumber != null) ...[
          Text(
            driver.doNumber!,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _orange,
            ),
          ),
        ],
      ],
    );
  }
}

// ── Info row ──────────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Muatan progress bar ────────────────────────────────────────────────────────
class _MuatanBar extends StatelessWidget {
  final DriverData driver;
  const _MuatanBar({required this.driver});

  @override
  Widget build(BuildContext context) {
    final cur = driver.muatanTon ?? 0;
    final max = driver.muatanMaxTon ?? 4.0;
    final pct = (cur / max).clamp(0.0, 1.0);
    final pctInt = (pct * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.inventory_2_outlined, size: 12, color: _amber),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                driver.muatanLabel ?? 'Muatan',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ),
            Text(
              '$cur / ${max.toStringAsFixed(0)} Ton ($pctInt%)',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(
              pct > 0.8 ? _red : _orange,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Avatar widget (foto nyata / fallback) ──────────────────────────────────────
class _AvatarWidget extends StatelessWidget {
  final DriverData driver;
  final double size;
  const _AvatarWidget({required this.driver, required this.size});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: driver.assetPath != null
          ? Image.asset(
              driver.assetPath!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (ctx, err, stack) => _fallback(),
            )
          : _fallback(),
    );
  }

  Widget _fallback() {
    final initials = driver.name
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w[0])
        .join();
    return Container(
      width: size,
      height: size,
      color: driver.statusColor.withValues(alpha: 0.15),
      child: Center(
        child: Text(
          initials.toUpperCase(),
          style: TextStyle(
            fontSize: size * 0.32,
            fontWeight: FontWeight.w900,
            color: driver.statusColor,
          ),
        ),
      ),
    );
  }
}
