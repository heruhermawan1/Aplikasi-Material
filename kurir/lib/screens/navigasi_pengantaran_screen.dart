import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'bukti_pod_screen.dart';
import 'detail_surat_jalan_screen.dart';
import 'lapor_masalah_screen.dart';

class NavigasiPengantaranScreen extends StatefulWidget {
  final DeliveryTask task;
  final bool isEmbeddedTab;

  const NavigasiPengantaranScreen({
    super.key,
    required this.task,
    this.isEmbeddedTab = false,
  });

  @override
  State<NavigasiPengantaranScreen> createState() => _NavigasiPengantaranScreenState();
}

class _NavigasiPengantaranScreenState extends State<NavigasiPengantaranScreen> {
  bool _darkMapMode = false;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            if (widget.isEmbeddedTab) {
              context.read<KurirProvider>().setShellIndex(0);
            } else {
              Navigator.pop(context);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Flexible(
                  child: Text(
                    'Navigasi Pengantaran',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 6),
                StatusPill(
                  label: task.doNumber,
                  bgColor: KurirColors.primarySoft,
                  textColor: KurirColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  fontSize: 10.5,
                ),
              ],
            ),
            Text(
              'Tunas Harapan • Isuzu Elf (${task.plateNumber})',
              style: const TextStyle(
                fontSize: 11,
                color: KurirColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => showContactActionSheet(
              context,
              name: task.adminName,
              role: 'Dispatcher Darurat ${task.storeShortName}',
              phone: task.adminPhone,
            ),
            icon: const Icon(
              Icons.headset_mic_outlined,
              color: KurirColors.danger,
              size: 21,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => _darkMapMode = !_darkMapMode);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _darkMapMode
                        ? 'Mode Peta Malam diaktifkan'
                        : 'Mode Peta Siang diaktifkan',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.layers_outlined, size: 21),
          ),
        ],
      ),
      body: Column(
        children: [
          // Green Turn-by-turn Banner
          Container(
            color: KurirColors.successDark,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.turn_left_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '200 m',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Lajur Kiri',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      const Text(
                        'Belok Kiri ke Jl. Kenanga Raya',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'LALU',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          '450m',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Interactive Map Area + Bottom Delivery Sheet
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  BekasiRouteMapWidget(
                    height: 310,
                    destinationTitle: 'Proyek Ruko Kenanga',
                    plateNumber: task.plateNumber,
                    showFloatingControls: true,
                    darkMode: _darkMapMode,
                    onRecenter: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Posisi GPS armada terpusat (Akurasi ±3m)'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    onTrafficToggle: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lalu lintas Jl. Ahmad Yani terpantau lancar'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),

                  // Bottom Sheet Card
                  Container(
                    transform: Matrix4.translationValues(0, -14, 0),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 14,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: KurirColors.border,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Flexible(
                              child: StatusPill(
                                label: 'DALAM PERJALANAN',
                                bgColor: KurirColors.primarySoft,
                                textColor: KurirColors.primary,
                                showDot: true,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Dispatch: Admin ${task.storeShortName}',
                                textAlign: TextAlign.right,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: KurirColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                task.customerName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: KurirColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: KurirColors.border),
                              ),
                              child: const Text(
                                'Penerima Proyek',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 16,
                              color: KurirColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: KurirColors.textSecondary,
                                    height: 1.35,
                                  ),
                                  children: [
                                    TextSpan(text: '${task.address}\n'),
                                    TextSpan(
                                      text: '(${task.landmark})',
                                      style: const TextStyle(
                                        color: KurirColors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 3 Quick Contact Buttons
                        Row(
                          children: [
                            Expanded(
                              child: _QuickContactBtn(
                                icon: Icons.call_rounded,
                                iconColor: KurirColors.primary,
                                label: 'Telepon',
                                onTap: () => showContactActionSheet(
                                  context,
                                  name: task.customerName,
                                  role: 'Penerima Proyek',
                                  phone: task.customerPhone,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickContactBtn(
                                icon: Icons.chat_rounded,
                                iconColor: KurirColors.success,
                                label: 'WhatsApp',
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Mengirim pesan WA ke ${task.customerName}...'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _QuickContactBtn(
                                icon: Icons.storefront_rounded,
                                iconColor: KurirColors.primary,
                                label: 'Toko Admin',
                                onTap: () => showContactActionSheet(
                                  context,
                                  name: task.adminName,
                                  role: 'Toko Admin ${task.storeShortName}',
                                  phone: task.adminPhone,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Yellow Truck Access Warning
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: KurirColors.warningSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: KurirColors.warningBorder),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                                color: KurirColors.warning,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'CATATAN AKSES TRUK & BONGKAR',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF92400E),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      task.truckAccessNote,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF78350F),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Cargo Strip
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailSuratJalanScreen(task: task),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: KurirColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: KurirColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  size: 18,
                                  color: KurirColors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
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
                                      Text(
                                        'Total Berat Muatan: ~${task.totalWeightKg} kg (Isuzu Elf)',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: KurirColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.description_outlined,
                                  size: 19,
                                  color: KurirColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Primary CTA: Tiba di Lokasi Bongkar
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BuktiPodScreen(task: task),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: KurirColors.primaryDark,
                            ),
                            icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                            label: const Text('Tiba di Lokasi Bongkar'),
                          ),
                        ),
                        const SizedBox(height: 10),

                        Center(
                          child: TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => LaporMasalahScreen(initialTask: task),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.warning_amber_rounded,
                              size: 16,
                              color: KurirColors.danger,
                            ),
                            label: const Text(
                              'Ada Kendala Jalan / Alamat Tidak Ditemukan?',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: KurirColors.danger,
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
          ),
        ],
      ),
    );
  }
}

class _QuickContactBtn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickContactBtn({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: KurirColors.surfaceAlt,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      ),
      icon: Icon(icon, size: 16, color: iconColor),
      label: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: KurirColors.textPrimary,
        ),
      ),
    );
  }
}
