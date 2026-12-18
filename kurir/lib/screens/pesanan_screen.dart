import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'bukti_pod_screen.dart';
import 'detail_surat_jalan_screen.dart';
import 'navigasi_pengantaran_screen.dart';
import 'verifikasi_muat_screen.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  final _searchController = TextEditingController();
  int _filterIndex = 0; // 0: Semua, 1: Perlu Diantar, 2: Dalam Rute, 3: Selesai

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final allTasks = provider.tasks;
    final query = _searchController.text.trim().toLowerCase();

    final perluCount = allTasks.where((t) => t.status == DeliveryTaskStatus.perluDiantar).length;
    final ruteCount = allTasks.where((t) => t.status == DeliveryTaskStatus.dalamRute).length;
    final selesaiCount = allTasks.where((t) => t.status == DeliveryTaskStatus.selesai).length;

    final filtered = allTasks.where((task) {
      if (_filterIndex == 1 && task.status != DeliveryTaskStatus.perluDiantar) return false;
      if (_filterIndex == 2 && task.status != DeliveryTaskStatus.dalamRute) return false;
      if (_filterIndex == 3 && task.status != DeliveryTaskStatus.selesai) return false;
      if (query.isNotEmpty) {
        final match = task.sjNumber.toLowerCase().contains(query) ||
            task.doNumber.toLowerCase().contains(query) ||
            task.customerName.toLowerCase().contains(query) ||
            task.address.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        toolbarHeight: 58,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: KurirColors.primarySoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: KurirColors.primaryBorder),
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                color: KurirColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MyDriver',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.primary,
                  ),
                ),
                Text(
                  'Pesanan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: KurirColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Semua pemberitahuan pesanan telah dibaca'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.notifications_none_rounded, size: 23),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () => provider.setShellIndex(4),
              child: const Center(child: DriverAvatar(size: 32)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Header Title + Shift Pill + Filter Button
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Text(
                  'Daftar Tugas\nPengantaran',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                    height: 1.15,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              StatusPill(
                label: 'Shift\nPagi',
                bgColor: KurirColors.successSoft,
                textColor: KurirColors.success,
                borderColor: KurirColors.successBorder,
                showDot: true,
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                fontSize: 11.5,
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: KurirColors.border),
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    setState(() => _filterIndex = (_filterIndex + 1) % 4);
                  },
                  icon: const Icon(Icons.tune_rounded, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Meta Info Row
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Toko Bangunan\nTunas Harapan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.primary,
                    height: 1.3,
                  ),
                ),
              ),
              const Expanded(
                child: Text(
                  'Dispatch\nAdmin',
                  style: TextStyle(
                    fontSize: 12,
                    color: KurirColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '${allTasks.length + 3} Tugas Hari\nIni',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textPrimary,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Search Box
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Cari No. Surat Jalan, Pelanggan, atau Lokasi',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: KurirColors.textSecondary,
                size: 21,
              ),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: KurirColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: KurirColors.border),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterPillChip(
                  label: 'Semua Tugas',
                  count: '${allTasks.length + 3}',
                  selected: _filterIndex == 0,
                  onTap: () => setState(() => _filterIndex = 0),
                ),
                const SizedBox(width: 8),
                _FilterPillChip(
                  label: 'Perlu Diantar',
                  count: '$perluCount',
                  selected: _filterIndex == 1,
                  onTap: () => setState(() => _filterIndex = 1),
                ),
                const SizedBox(width: 8),
                _FilterPillChip(
                  label: 'Dalam Rute',
                  count: '$ruteCount',
                  selected: _filterIndex == 2,
                  onTap: () => setState(() => _filterIndex = 2),
                ),
                const SizedBox(width: 8),
                _FilterPillChip(
                  label: 'Selesai',
                  count: '$selesaiCount',
                  selected: _filterIndex == 3,
                  onTap: () => setState(() => _filterIndex = 3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KurirColors.border),
              ),
              child: const Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 38, color: KurirColors.textMuted),
                  SizedBox(height: 8),
                  Text(
                    'Tidak ada tugas pengantaran yang cocok',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            )
          else
            ...filtered.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _DeliveryOrderCard(task: task),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterPillChip extends StatelessWidget {
  final String label;
  final String count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPillChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? KurirColors.primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? KurirColors.primaryDark : KurirColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : KurirColors.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              count,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white70 : KurirColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryOrderCard extends StatelessWidget {
  final DeliveryTask task;

  const _DeliveryOrderCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final isPending = task.status == DeliveryTaskStatus.perluDiantar;
    final isInRoute = task.status == DeliveryTaskStatus.dalamRute;
    final isDone = task.status == DeliveryTaskStatus.selesai;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KurirColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top SJ number + Target chip + Status text
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    task.sjNumber,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                      color: isDone
                          ? KurirColors.textSecondary
                          : KurirColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: () =>
                        copyTextWithFeedback(context, task.sjNumber, 'Surat Jalan'),
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 14,
                      color: KurirColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (!isDone)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Text(
                    task.targetTime,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                ),
              if (isPending)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: KurirColors.warning),
                    SizedBox(width: 4),
                    Text(
                      'Perlu Diantar',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.warning,
                      ),
                    ),
                  ],
                )
              else if (isInRoute)
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: KurirColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Dalam Rute',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.primary,
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded, size: 14, color: KurirColors.success),
                    const SizedBox(width: 3),
                    Text(
                      task.targetTime,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.success,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const Divider(height: 18, color: KurirColors.border),

          // Customer Name + Right badge
          Row(
            children: [
              Expanded(
                child: Text(
                  task.customerName,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              if (isPending && task.priorityLabel != null)
                Text(
                  task.priorityLabel!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.primary,
                  ),
                )
              else if (isInRoute)
                const Row(
                  children: [
                    Icon(Icons.navigation_rounded, size: 13, color: KurirColors.primary),
                    SizedBox(width: 3),
                    Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: KurirColors.primary,
                      ),
                    ),
                  ],
                )
              else if (isDone)
                const Row(
                  children: [
                    Icon(Icons.verified_outlined, size: 14, color: KurirColors.success),
                    SizedBox(width: 3),
                    Text(
                      'POD Terverifikasi',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.success,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 5),

          // Assigned by admin
          Row(
            children: [
              const Icon(
                Icons.badge_outlined,
                size: 14,
                color: KurirColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      color: KurirColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'Ditugaskan oleh: '),
                      TextSpan(
                        text: 'Admin ${task.storeShortName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // Address + Distance
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isInRoute ? Icons.near_me_outlined : Icons.location_on_outlined,
                size: 15,
                color: isInRoute ? KurirColors.primary : KurirColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isDone
                      ? task.address
                      : '${task.address} (${task.distanceKm} km)',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: KurirColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),

          // Inner Muatan Material Box
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: KurirColors.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: KurirColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFFE2E8F0)
                        : KurirColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isDone
                        ? Icons.format_paint_outlined
                        : isInRoute
                            ? Icons.roofing_rounded
                            : Icons.inventory_2_outlined,
                    size: 18,
                    color: isDone ? KurirColors.textSecondary : KurirColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              isDone ? 'MUATAN TERKIRIM' : 'MUATAN MATERIAL',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: KurirColors.textSecondary,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isDone
                                ? '${task.totalWeightKg} kg'
                                : 'Est: ${task.totalWeightKg} kg',
                            style: const TextStyle(
                              fontSize: 11,
                              color: KurirColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task.itemsSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Bottom Action Buttons
          Row(
            children: [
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
                    Icons.description_outlined,
                    size: 16,
                    color: KurirColors.primary,
                  ),
                  label: const Text(
                    'Buka Surat Jalan',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: isDone
                    ? OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BuktiPodScreen(task: task),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KurirColors.primary,
                          side: const BorderSide(color: KurirColors.primaryBorder),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lihat Bukti POD',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            SizedBox(width: 3),
                            Icon(Icons.chevron_right_rounded, size: 16),
                          ],
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: () {
                          if (isPending) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => VerifikasiMuatScreen(task: task),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NavigasiPengantaranScreen(task: task),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KurirColors.primaryDark,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: Icon(
                          isPending
                              ? Icons.local_shipping_outlined
                              : Icons.directions_outlined,
                          size: 17,
                        ),
                        label: Text(
                          isPending ? 'Mulai Antar' : 'Buka Navigasi',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
