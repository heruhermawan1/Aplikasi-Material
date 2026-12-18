import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';

class SopKeselamatanScreen extends StatelessWidget {
  const SopKeselamatanScreen({super.key});

  static const _sopItems = [
    (
      title: 'SOP-01: Semen Sak & Mortar',
      badge: 'Maks 2.5 Ton',
      desc:
          'Tutup terpal rapat PVC, batas tumpukan 8 sak (~1.2m), distribusi bobot 60% gardan belakang.',
    ),
    (
      title: 'SOP-02: Besi Beton & Baja Ringan',
      badge: 'Muatan Panjang',
      desc:
          'Wajib ikat sling baja 3 titik, pasang bendera merah di ujung lebih 50cm, pasang balok ganjal.',
    ),
    (
      title: 'SOP-03: Bata Ringan (Hebel) & Keramik',
      badge: 'Material Rapuh',
      desc:
          'Wajib corner protector sudut, sabuk ratchet kencang, batasi kecepatan maks 40 km/jam.',
    ),
    (
      title: 'SOP-04: APD & Keselamatan Bongkar Muat',
      badge: 'Wajib K3',
      desc:
          'Wajib helm K3, rompi reflektor terang, sarung tangan tebal, sepatu safety besi.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SOP & Keselamatan Kerja',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Armada TB Tunas Harapan • NIK: ${driver.nik}',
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
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Regulasi K3 Logistik PT TB Makmur Sentosa Rev. 2025'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.info_outline_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Emergency & Dispatcher Card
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
                      Icons.phone_in_talk_outlined,
                      size: 19,
                      color: KurirColors.primaryDark,
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'Bantuan Darurat &\nDispatcher',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          height: 1.25,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: KurirColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: KurirColors.border),
                      ),
                      child: const Text(
                        'VHF Saluran CH-08 • Standby\n24 Jam',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: KurirColors.textSecondary,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22, color: KurirColors.border),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => showContactActionSheet(
                          context,
                          name: 'Pak H. Bambang',
                          role: 'Koordinator Lapangan & Dispatcher',
                          phone: '0812-8800-4455',
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: KurirColors.primaryDark,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.call_outlined,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      'Telepon\nDispatcher',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Pak H. Bambang (Koor.\nLap)',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => showContactActionSheet(
                          context,
                          name: 'Tim Mekanik & Derek 24J',
                          role: 'Darurat Armada Mogok / Ban Pecah',
                          phone: '0811-9000-7711',
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: KurirColors.border),
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.car_repair_rounded,
                                    color: KurirColors.textPrimary,
                                    size: 18,
                                  ),
                                  SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      'Mekanik & Derek',
                                      style: TextStyle(
                                        color: KurirColors.textPrimary,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 14),
                              Text(
                                'Mogok / Ban Pecah',
                                style: TextStyle(
                                  color: KurirColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'PROSEDUR PENGIKATAN & MUATAN',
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
                  'Wajib patuh regulasi K3',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: KurirColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ..._sopItems.map(
            (sop) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KurirColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            sop.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: KurirColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: KurirColors.border),
                          ),
                          child: Text(
                            sop.badge,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      sop.desc,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: KurirColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          const Text(
            'DOKUMEN & PANDUAN KERJA',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: KurirColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: KurirColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                  title: const Text(
                    'Buku Pedoman Pengemudi Truk',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'PDF, 2.4 MB • Versi Cetak Lapangan',
                    style: TextStyle(fontSize: 11.5, color: KurirColors.textSecondary),
                  ),
                  trailing: const Icon(
                    Icons.download_rounded,
                    color: KurirColors.textSecondary,
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Mengunduh Buku Pedoman Pengemudi Truk (2.4 MB)...'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 66, color: KurirColors.border),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: KurirColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.headset_mic_outlined,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                  title: const Text(
                    'Pusat Pengaduan Insiden',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    '1500-888 • Layanan Bebas Pulsa Driver 24 Jam',
                    style: TextStyle(fontSize: 11.5, color: KurirColors.textSecondary),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: KurirColors.textSecondary,
                  ),
                  onTap: () => showContactActionSheet(
                    context,
                    name: 'Pusat Pengaduan Insiden K3',
                    role: 'Layanan Bebas Pulsa Driver 24 Jam',
                    phone: '1500-888',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Divisi Operasional & K3 PT TB Makmur Sentosa • Dokumen Resmi Pengemudi Logistik',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: KurirColors.textMuted, height: 1.4),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: KurirColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    provider.confirmSopCompliance();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Konfirmasi kepatuhan SOP & K3 tercatat'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KurirColors.primaryDark,
                  ),
                  icon: const Icon(Icons.verified_user_outlined, size: 19),
                  label: const Text('Konfirmasi Telah Membaca & Patuh SOP'),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                provider.lastSopConfirmedAt != null
                    ? 'Verifikasi K3 Sistem Logistik • Dikonfirmasi Baru Saja'
                    : 'Verifikasi K3 Sistem Logistik • Terakhir dicek: Hari ini',
                style: const TextStyle(fontSize: 11, color: KurirColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
