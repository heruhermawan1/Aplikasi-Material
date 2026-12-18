import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'bukti_pod_screen.dart';
import 'detail_surat_jalan_screen.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final _searchCtrl = TextEditingController();
  int _chipIdx = 0; // 0: Semua, 1: Hari Ini, 2: Bulan Ini, 3: Kendala
  String _selectedMonth = 'Bulan Oktober 2025';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;
    final history = provider.historyTasks;
    final query = _searchCtrl.text.trim().toLowerCase();

    final filtered = history.where((item) {
      if (_chipIdx == 1 && !(item.completedTime?.contains('26 Okt') ?? false)) {
        return false;
      }
      if (_chipIdx == 3 && item.status != DeliveryTaskStatus.kendala) {
        return false;
      }
      if (query.isNotEmpty) {
        final match = item.doNumber.toLowerCase().contains(query) ||
            item.customerName.toLowerCase().contains(query) ||
            item.address.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => provider.setShellIndex(0),
          icon: const Icon(Icons.menu_rounded),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Surat Jalan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Armada Tunas Harapan • ${driver.plateNumber}',
              style: const TextStyle(
                fontSize: 11.5,
                color: KurirColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _pickMonthSheet(context),
            icon: const Icon(Icons.calendar_today_outlined, size: 20),
          ),
          IconButton(
            onPressed: () => setState(() => _chipIdx = (_chipIdx + 1) % 4),
            icon: const Icon(Icons.tune_rounded, size: 21),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Performa Driver Card
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      color: KurirColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'Performa Driver',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _pickMonthSheet(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: KurirColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: KurirColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedMonth,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Total Antar',
                              style: TextStyle(
                                fontSize: 11,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: KurirColors.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${driver.totalDoMonth} ',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'DO',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: KurirColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                            StatusPill(
                              label: '100% Selesai',
                              bgColor: KurirColors.successSoft,
                              textColor: KurirColors.success,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              fontSize: 10,
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(color: KurirColors.border),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'SLA Tepat Waktu',
                              style: TextStyle(
                                fontSize: 11,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${driver.slaPercent}%',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Target ≥ 95%',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(color: KurirColors.border),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Total Tonase',
                              style: TextStyle(
                                fontSize: 11,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: KurirColors.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${driver.totalTonase} ',
                                    style: const TextStyle(
                                      fontSize: 18.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(
                                    text: 'Ton',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: KurirColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Pasir, Besi, Semen',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 22, color: KurirColors.border),
                Row(
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: KurirColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    const Flexible(
                      child: Text(
                        'Isuzu Elf 4 Roda',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        driver.storeName,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Search input
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Cari nomor DO, pelanggan, atau alamat...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: KurirColors.textSecondary,
              ),
              suffixIcon: IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pencarian suara siap digunakan'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(
                  Icons.mic_none_rounded,
                  size: 20,
                  color: KurirColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _HistoryChip(
                  label: 'Semua',
                  count: '${driver.totalDoMonth}',
                  selected: _chipIdx == 0,
                  onTap: () => setState(() => _chipIdx = 0),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Hari Ini',
                  count: '3',
                  selected: _chipIdx == 1,
                  onTap: () => setState(() => _chipIdx = 1),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Bulan Ini (${driver.totalDoMonth})',
                  selected: _chipIdx == 2,
                  onTap: () => setState(() => _chipIdx = 2),
                ),
                const SizedBox(width: 8),
                _HistoryChip(
                  label: 'Kendala',
                  dotColor: KurirColors.warning,
                  selected: _chipIdx == 3,
                  onTap: () => setState(() => _chipIdx = 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'DAFTAR SURAT JALAN',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Urut: Waktu Penyelesaian',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: KurirColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...filtered.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _HistoryDoCard(task: task),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Tunas Harapan Fleet Logistics System • Android v3.8.4',
              style: TextStyle(
                fontSize: 11,
                color: KurirColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _pickMonthSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Periode Riwayat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...[
              'Bulan Oktober 2025',
              'Bulan September 2025',
              'Bulan Agustus 2025',
            ].map(
              (m) => ListTile(
                title: Text(m, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: _selectedMonth == m
                    ? const Icon(Icons.check_rounded, color: KurirColors.primary)
                    : null,
                onTap: () {
                  setState(() => _selectedMonth = m);
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  final String label;
  final String? count;
  final Color? dotColor;
  final bool selected;
  final VoidCallback onTap;

  const _HistoryChip({
    required this.label,
    this.count,
    this.dotColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0064CC) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? const Color(0xFF0064CC) : KurirColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null && !selected) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : KurirColors.textPrimary,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : KurirColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count!,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : KurirColors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryDoCard extends StatelessWidget {
  final DeliveryTask task;

  const _HistoryDoCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final isIssue = task.status == DeliveryTaskStatus.kendala;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isIssue ? const Color(0xFFFFFDF5) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isIssue ? KurirColors.warningBorder : KurirColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIssue ? Icons.warning_amber_rounded : Icons.description_outlined,
                size: 16,
                color: isIssue ? KurirColors.warning : KurirColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  task.doNumber,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              StatusPill(
                label: isIssue ? 'Kendala Teratasi' : 'Terkirim',
                icon: isIssue
                    ? Icons.check_circle_outline_rounded
                    : Icons.check_circle_rounded,
                bgColor: isIssue ? KurirColors.warningSoft : KurirColors.successSoft,
                textColor: isIssue ? KurirColors.warning : KurirColors.success,
                borderColor:
                    isIssue ? KurirColors.warningBorder : KurirColors.successBorder,
                fontSize: 11,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 13,
                color: KurirColors.textMuted,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${task.completedTime ?? task.etaLabel}  •  ${task.distanceKm} km${task.doNumber.endsWith('014') ? ' (Terkirim tepat waktu)' : ''}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: KurirColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),

          // Address Subcard
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isIssue ? Colors.white : KurirColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: KurirColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isIssue
                      ? Icons.storefront_outlined
                      : Icons.location_on_outlined,
                  size: 18,
                  color: KurirColors.textSecondary,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.customerName,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task.address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: KurirColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),

          // Material Subcard
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isIssue ? Colors.white : KurirColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isIssue
                          ? Icons.local_shipping_outlined
                          : Icons.inventory_2_outlined,
                      size: 14,
                      color: KurirColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        task.items.first.category,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: KurirColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '~${task.totalWeightKg} kg',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: KurirColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  task.itemsSummary,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),

          if (isIssue && task.issueResolutionNote != null)
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: KurirColors.warningSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KurirColors.warningBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: KurirColors.warning,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Catatan Operasional Lapangan:',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.issueResolutionNote!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF78350F),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: KurirColors.successSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: KurirColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.podSummaryText ??
                          'TTD Penerima Valid • 2 Foto Dokumentasi Geotag',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: KurirColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    task.podBadgeText ?? 'Lengkap',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: KurirColors.success,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 11),

          if (isIssue)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailSuratJalanScreen(task: task),
                    ),
                  );
                },
                icon: const Icon(Icons.description_outlined, size: 16),
                label: const Text('Log Koordinasi Toko'),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuktiPodScreen(task: task),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.camera_alt_outlined,
                      size: 16,
                      color: KurirColors.primary,
                    ),
                    label: const Text(
                      'Lihat Bukti POD',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                if (task.doNumber.endsWith('014')) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailSuratJalanScreen(task: task),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.receipt_long_outlined,
                        size: 16,
                        color: KurirColors.textSecondary,
                      ),
                      label: const Text(
                        'Detail Surat Jalan',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
