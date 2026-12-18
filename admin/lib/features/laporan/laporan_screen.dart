import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/admin_theme.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});
  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  String _selectedPeriod = 'Hari Ini';

  // Data per periode
  static const _data = {
    'Hari Ini': {
      'omzet': 'Rp 14,8jt',
      'omzetChange': '+16%',
      'pesanan': '24',
      'pesananChange': '+3',
      'pelanggan': '18',
      'pelangganChange': '+2',
      'avgOrder': 'Rp617rb',
      'terlaris': [
        ['Semen Tiga Roda 50kg', 12, 936000.0],
        ['Besi Beton 10mm', 8, 1080000.0],
        ['Pasir Pasang m³', 5, 1600000.0],
      ],
    },
    'Minggu Ini': {
      'omzet': 'Rp 52jt',
      'omzetChange': '+11%',
      'pesanan': '86',
      'pesananChange': '+12',
      'pelanggan': '64',
      'pelangganChange': '+9',
      'avgOrder': 'Rp604rb',
      'terlaris': [
        ['Semen Portland Tiga Roda 50kg', 68, 5304000.0],
        ['Besi Beton Ulir SNI 13mm', 44, 5940000.0],
        ['Wiremesh M6 2.1x5.4m', 32, 9280000.0],
        ['Cat Waterproofing 4kg', 28, 4620000.0],
      ],
    },
    'Bulan Ini': {
      'omzet': 'Rp 87jt',
      'omzetChange': '+15%',
      'pesanan': '182',
      'pesananChange': '+24',
      'pelanggan': '145',
      'pelangganChange': '+18',
      'avgOrder': 'Rp478rb',
      'terlaris': [
        ['Semen Portland Tiga Roda 50kg', 148, 11544000.0],
        ['Besi Beton Ulir SNI 13mm', 112, 15120000.0],
        ['Wiremesh M6 2.1x5.4m', 94, 27260000.0],
        ['Cat Waterproofing No Drop 4kg', 78, 12870000.0],
        ['Kawat Bendrat 1kg', 65, 1170000.0],
      ],
    },
  };

  String _fmt(double v) {
    final n = v.toInt();
    if (n >= 1000000) return 'Rp ${(n / 1000000).toStringAsFixed(1)}jt';
    final s = n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return 'Rp $s';
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final d = _data[_selectedPeriod]!;
    final terlaris = d['terlaris'] as List;
    final skuAktif = admin.products.length;
    final stokMenipis = admin.criticalProducts.length;
    final stokHabis = admin.products.where((p) => p.stok == 0).length;

    return Column(
      children: [
        // Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              const Text(
                'Laporan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _exportLaporan(context, admin, d),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AdminTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Ekspor Laporan',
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
        // Body
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter periode
                Row(
                  children: [
                    _periodBtn('Hari Ini'),
                    const SizedBox(width: 8),
                    _periodBtn('Minggu Ini'),
                    const SizedBox(width: 8),
                    _periodBtn('Bulan Ini'),
                  ],
                ),
                const SizedBox(height: 16),

                // KPI
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    key: ValueKey(_selectedPeriod),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _kpiCard(
                              'Total Omzet',
                              d['omzet'] as String,
                              d['omzetChange'] as String,
                              const Color(0xFF16A34A),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _kpiCard(
                              'Pesanan',
                              d['pesanan'] as String,
                              d['pesananChange'] as String,
                              AdminTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _kpiCard(
                              'Pelanggan',
                              d['pelanggan'] as String,
                              d['pelangganChange'] as String,
                              const Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _kpiCard(
                              'Rata-rata Order',
                              d['avgOrder'] as String,
                              '',
                              const Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Stok
                _sectionHeader('Ringkasan Stok'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _stockStat(
                        'Total SKU',
                        '$skuAktif',
                        AdminTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stockStat(
                        'Stok Menipis',
                        '$stokMenipis',
                        const Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stockStat(
                        'Stok Habis',
                        '$stokHabis',
                        const Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Produk terlaris
                _sectionHeader(
                  'Produk Terlaris ${_selectedPeriod == 'Hari Ini' ? 'Hari Ini' : _selectedPeriod}',
                ),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    key: ValueKey('terlaris_$_selectedPeriod'),
                    children: terlaris.asMap().entries.map((e) {
                      final idx = e.key;
                      final item = e.value as List;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: idx == 0
                                    ? const Color(0xFFFFFBEB)
                                    : const Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${idx + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: idx == 0
                                        ? const Color(0xFFD97706)
                                        : AdminTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item[0] as String,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AdminTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${item[1]} terjual',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AdminTheme.primary,
                                  ),
                                ),
                                Text(
                                  _fmt(item[2] as double),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AdminTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _exportLaporan(
    BuildContext context,
    AdminProvider admin,
    Map<String, dynamic> d,
  ) {
    final terlaris = (d['terlaris'] as List)
        .map(
          (e) =>
              '· ${(e as List)[0]}: ${(e)[1]} terjual (${fmtRp((e)[2] as double)})',
        )
        .join('\n');
    final text =
        'LAPORAN ${_selectedPeriod.toUpperCase()} – ${admin.storeName}\n'
        'Omzet periode : ${d['omzet']} (${d['omzetChange']})\n'
        'Pesanan       : ${d['pesanan']} (${d['pesananChange']})\n'
        'Omzet aktif sistem: ${fmtRp(admin.omzetTotal)} dari ${admin.transaksiCount} transaksi\n'
        'Total SKU aktif: ${admin.products.length} · Menipis: ${admin.criticalProducts.length}\n'
        'Total bon     : ${fmtRp(admin.bonTotal)} · Pengeluaran: ${fmtRp(admin.expenseTotal)}\n'
        'Produk terlaris:\n$terlaris';
    copyText(context, text, 'Laporan $_selectedPeriod');
  }

  Widget _periodBtn(String label) {
    final active = _selectedPeriod == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AdminTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? AdminTheme.primary : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AdminTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _kpiCard(String label, String value, String change, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AdminTheme.textSecondary,
            ),
          ),
          if (change.isNotEmpty)
            Text(
              change,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF16A34A),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stockStat(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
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

  Widget _sectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AdminTheme.textPrimary,
      ),
    );
  }
}
