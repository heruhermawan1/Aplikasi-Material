import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';

class LaporMasalahScreen extends StatefulWidget {
  final DeliveryTask? initialTask;

  const LaporMasalahScreen({super.key, this.initialTask});

  @override
  State<LaporMasalahScreen> createState() => _LaporMasalahScreenState();
}

class _LaporMasalahScreenState extends State<LaporMasalahScreen> {
  int _selectedCategoryIdx = 0;
  late TextEditingController _doCtrl;
  final _descCtrl = TextEditingController();
  String? _photo1Name;
  String? _photo2Name;

  static const _categories = [
    (
      title: 'Kendala GPS & Peta',
      desc: 'Rute salah arah, portal batas tinggi, jalan ditutup / dialihkan',
    ),
    (
      title: 'Gagal Unggah Foto Bukti Terima',
      desc: 'POD error, gambar gagal terunggah, atau timeout jaringan',
    ),
    (
      title: 'Kerusakan / Kendala Truk Armada',
      desc: 'Mogok mesin, ban pecah/bocor, hidrolik bak macet',
    ),
    (
      title: 'Masalah di Lokasi Proyek / Pelanggan',
      desc: 'Penerima tidak ada di tempat, muatan ditolak, akses gang sempit',
    ),
    (
      title: 'Gangguan Aplikasi / Bug Sistem',
      desc: 'Aplikasi freeze, layar hitam, atau mendadak auto-logout',
    ),
  ];

  @override
  void initState() {
    super.initState();
    final initialText = widget.initialTask != null
        ? '${widget.initialTask!.doNumber} (${widget.initialTask!.customerName})'
        : 'DO-2024-TBMS-0882 (Bpk. Hendra - Per...';
    _doCtrl = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _doCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment(int slot) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() {
          if (slot == 1) {
            _photo1Name = picked.name;
          } else {
            _photo2Name = picked.name;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          if (slot == 1) {
            _photo1Name = 'bukti_kendala_1.jpg';
          } else {
            _photo2Name = 'bukti_tambahan_2.jpg';
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;
    final charCount = _descCtrl.text.length;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lapor Masalah Teknis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Armada Tunas Harapan • NIK: ${driver.nik}',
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
            onPressed: () => _showHistorySheet(context, provider),
            icon: const Icon(Icons.history_rounded, size: 22),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tiket kendala langsung diteruskan ke Dispatcher'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.help_outline_rounded, size: 22),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Telemetry Diagnostics Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: KurirColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'DIAGNOSA TELEMETRI GAWAI & ARMADA',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: 'Sinkron\nAktif',
                      bgColor: KurirColors.successSoft,
                      textColor: KurirColors.success,
                      borderColor: KurirColors.successBorder,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      fontSize: 10.5,
                    ),
                  ],
                ),
                const Divider(height: 20, color: KurirColors.border),
                const _TelemetryRow(
                  icon: Icons.cell_tower_rounded,
                  label: 'Status Jaringan',
                  value: '4G Telkomsel (Sinyal Kuat - RSRP -82dBm)',
                ),
                const Divider(height: 18, color: KurirColors.border),
                const _TelemetryRow(
                  icon: Icons.gps_fixed_rounded,
                  label: 'Akurasi GPS',
                  value: '±3 Meter (GNSS Lock Aktif)',
                ),
                const Divider(height: 18, color: KurirColors.border),
                const _TelemetryRow(
                  icon: Icons.terminal_rounded,
                  label: 'Versi Sistem',
                  value: 'MyDriver OS v2.4 (Build 420)',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // KATEGORI KENDALA OPERASIONAL *
          RichText(
            text: const TextSpan(
              text: 'KATEGORI KENDALA OPERASIONAL ',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: KurirColors.textPrimary,
                letterSpacing: 0.4,
              ),
              children: [
                TextSpan(
                  text: '*',
                  style: TextStyle(color: KurirColors.danger),
                ),
              ],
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
              children: List.generate(_categories.length, (i) {
                final cat = _categories[i];
                final selected = _selectedCategoryIdx == i;
                return Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.vertical(
                        top: i == 0 ? const Radius.circular(16) : Radius.zero,
                        bottom: i == _categories.length - 1
                            ? const Radius.circular(16)
                            : Radius.zero,
                      ),
                      onTap: () => setState(() => _selectedCategoryIdx = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected ? const Color(0xFF0064CC) : Colors.white,
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF0064CC)
                                      : KurirColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: selected
                                  ? const Center(
                                      child: CircleAvatar(
                                        radius: 3.5,
                                        backgroundColor: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cat.title,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: KurirColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    cat.desc,
                                    style: const TextStyle(
                                      fontSize: 11.8,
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
                    ),
                    if (i < _categories.length - 1)
                      const Divider(height: 1, color: KurirColors.border),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 18),

          // NOMOR SURAT JALAN / DELIVERY ORDER (DO)
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'NOMOR SURAT JALAN / DELIVERY ORDER (DO)',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Opsional',
                style: TextStyle(fontSize: 11.5, color: KurirColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 18,
                      color: KurirColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _doCtrl,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'Masukkan nomor DO / Surat Jalan',
                        ),
                      ),
                    ),
                    if (_doCtrl.text.isNotEmpty)
                      InkWell(
                        onTap: () => setState(() => _doCtrl.clear()),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: KurirColors.textMuted,
                        ),
                      ),
                  ],
                ),
                if (_doCtrl.text.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StatusPill(
                        label: 'Terkait Order Aktif',
                        bgColor: KurirColors.primarySoft,
                        textColor: KurirColors.primary,
                        showDot: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        fontSize: 10.5,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '• TB Makmur Sentosa',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),

          // KETERANGAN MASALAH LAPANGAN *
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: RichText(
                  text: const TextSpan(
                    text: 'KETERANGAN MASALAH LAPANGAN ',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: KurirColors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: KurirColors.danger),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$charCount/300',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: KurirColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          TextField(
            controller: _descCtrl,
            maxLines: 4,
            maxLength: 300,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              filled: true,
              fillColor: Colors.white,
              counterText: '',
              hintText:
                  'Contoh: Portal perumahan tingginya 2.2m sedangkan Isuzu Elf bak butuh 2.6m, pengemudi tertahan di depan gerbang...',
            ),
          ),
          const SizedBox(height: 18),

          // LAMPIRAN FOTO / BUKTI LAPANGAN
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'LAMPIRAN FOTO / BUKTI LAPANGAN',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Text(
                'Maks. 2 Foto',
                style: TextStyle(fontSize: 11.5, color: KurirColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _pickAttachment(1),
                  child: Container(
                    height: 122,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _photo1Name != null
                            ? KurirColors.primary
                            : KurirColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: _photo1Name != null
                                ? KurirColors.primarySoft
                                : KurirColors.surfaceAlt,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _photo1Name != null
                                ? Icons.check_circle_rounded
                                : Icons.camera_alt_outlined,
                            color: _photo1Name != null
                                ? KurirColors.primary
                                : KurirColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Foto Kendala / Lokasi',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: KurirColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _photo1Name ?? 'Kamera / Galeri',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: KurirColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _pickAttachment(2),
                  child: DashedBorderBox(
                    fillColor: KurirColors.surfaceAlt,
                    borderRadius: 14,
                    child: SizedBox(
                      height: 122,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _photo2Name != null
                                  ? Icons.check_circle_rounded
                                  : Icons.add_photo_alternate_outlined,
                              color: _photo2Name != null
                                  ? KurirColors.primary
                                  : KurirColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Foto Tambahan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _photo2Name ?? 'Opsional',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: KurirColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Priority Amber Note
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: KurirColors.warningSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KurirColors.warningBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '✳',
                  style: TextStyle(
                    fontSize: 15,
                    color: KurirColors.warning,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF78350F),
                        height: 1.45,
                      ),
                      children: [
                        TextSpan(
                          text: 'Laporan prioritas tinggi langsung masuk ke monitor ',
                        ),
                        TextSpan(
                          text: 'Dispatcher TB Makmur Sentosa.',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text:
                              ' Untuk keadaan darurat kecelakaan atau mogok di jalan tol, segera tekan ',
                        ),
                        TextSpan(
                          text: 'Telepon Darurat.',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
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
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: KurirColors.dangerSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: KurirColors.dangerBorder),
                    ),
                    child: IconButton(
                      tooltip: 'Telepon Darurat',
                      onPressed: () => showContactActionSheet(
                        context,
                        name: 'Telepon Darurat Dispatcher',
                        role: 'Siaga Darurat 24 Jam',
                        phone: driver.dispatcherPhone,
                      ),
                      icon: const Icon(
                        Icons.call_outlined,
                        color: KurirColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final desc = _descCtrl.text.trim();
                          if (desc.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Isi keterangan masalah lapangan terlebih dahulu'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          final report = provider.submitIssueReport(
                            category: _categories[_selectedCategoryIdx].title,
                            doReference: _doCtrl.text.trim(),
                            description: desc,
                            photoCount: (_photo1Name != null ? 1 : 0) +
                                (_photo2Name != null ? 1 : 0),
                          );
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              title: const Text(
                                'Laporan Kendala Terkirim',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              content: Text(
                                'Tiket ${report.ticketId} (${report.category}) telah masuk ke monitor Dispatcher TB Makmur Sentosa.',
                              ),
                              actions: [
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Selesai'),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0064CC),
                        ),
                        icon: const Icon(Icons.send_outlined, size: 18),
                        label: const Text('Kirim Laporan Kendala'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 13,
                    color: KurirColors.textMuted,
                  ),
                  SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Tiket otomatis dibuat di sistem logistik',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: KurirColors.textMuted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHistorySheet(BuildContext context, KurirProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Tiket Kendala Teknis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ...provider.issueReports.map(
              (r) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KurirColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: KurirColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          r.ticketId,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: KurirColors.primary,
                            fontSize: 12.5,
                          ),
                        ),
                        StatusPill(
                          label: 'Diterima Dispatcher',
                          bgColor: KurirColors.successSoft,
                          textColor: KurirColors.success,
                          fontSize: 10,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.category,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: KurirColors.textSecondary,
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
}

class _TelemetryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _TelemetryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: KurirColors.textMuted),
        const SizedBox(width: 9),
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: KurirColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: KurirColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
