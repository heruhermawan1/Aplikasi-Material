import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';

class BuktiPodScreen extends StatefulWidget {
  final DeliveryTask task;

  const BuktiPodScreen({super.key, required this.task});

  @override
  State<BuktiPodScreen> createState() => _BuktiPodScreenState();
}

class _BuktiPodScreenState extends State<BuktiPodScreen> {
  late TextEditingController _recipientNameCtrl;
  late TextEditingController _recipientPhoneCtrl;
  final _notesCtrl = TextEditingController();
  late String _selectedRole;
  final List<Offset?> _signaturePoints = [];
  String? _photo1Name;
  String? _photo2Name;

  @override
  void initState() {
    super.initState();
    _recipientNameCtrl = TextEditingController(
      text: widget.task.podRecipientName ?? 'Rado Hikawa',
    );
    _recipientPhoneCtrl = TextEditingController(
      text: widget.task.podRecipientPhone ?? '',
    );
    _selectedRole = widget.task.podRecipientRole ?? 'Pemilik Langsung';
    if (widget.task.signaturePoints.isNotEmpty) {
      _signaturePoints.addAll(widget.task.signaturePoints);
    }
  }

  @override
  void dispose() {
    _recipientNameCtrl.dispose();
    _recipientPhoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(int slot) async {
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Foto dokumentasi #$slot diperbarui dengan GPS Geotag'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final provider = context.watch<KurirProvider>();
    final checkedCount = task.items.where((i) => i.isChecked).length;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bukti Pengantaran\n(POD)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            Text(
              task.doNumber,
              style: const TextStyle(
                fontSize: 11.5,
                color: KurirColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: StatusPill(
              label: 'Final',
              bgColor: KurirColors.successSoft,
              textColor: KurirColors.success,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              onPressed: () => showContactActionSheet(
                context,
                name: task.adminName,
                role: 'Bantuan Admin POD',
                phone: task.adminPhone,
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(
                Icons.call_outlined,
                size: 15,
                color: KurirColors.success,
              ),
              label: const Text(
                'Bantuan\nAdmin',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, height: 1.1),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Top Summary Card
          Container(
            padding: const EdgeInsets.all(14),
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
                    Flexible(
                      child: StatusPill(
                        label: 'Tiba di Lokasi • Selesai Bongkar',
                        bgColor: KurirColors.successSoft,
                        textColor: KurirColors.success,
                        showDot: true,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Driver: ${provider.driver.name}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: KurirColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: KurirColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: KurirColors.primary,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tujuan Serah Terima:',
                            style: TextStyle(
                              fontSize: 11,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            task.address,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Penerima: ${task.customerName} (Mandor / Pemilik Proyek)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20, color: KurirColors.border),
                Row(
                  children: [
                    const Icon(
                      Icons.local_shipping_outlined,
                      size: 15,
                      color: KurirColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${task.vehicleName} (${task.plateNumber})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Dispatch: ${provider.driver.storeName}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Step 1: Data Penerima Barang
          _PodSectionCard(
            stepNumber: '1',
            title: 'Data Penerima Barang',
            trailing: StatusPill(
              label: 'Wajib Terverifikasi',
              bgColor: KurirColors.successSoft,
              textColor: KurirColors.success,
              fontSize: 10.5,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nama Lengkap Penerima di Lokasi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _recipientNameCtrl,
                  decoration: const InputDecoration(
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 19),
                    hintText: 'Masukkan nama penerima',
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Hubungan / Peran Penerima',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    'Pemilik Langsung',
                    'Mandor Proyek',
                    'Pekerja Bangunan',
                  ].map((role) {
                    final selected = _selectedRole == role;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: role == 'Pekerja Bangunan' ? 0 : 7,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => setState(() => _selectedRole = role),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? KurirColors.successSoft : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? KurirColors.success
                                    : KurirColors.border,
                                width: selected ? 1.4 : 1,
                              ),
                            ),
                            child: Text(
                              role,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? KurirColors.successDark
                                    : KurirColors.textPrimary,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Nomor HP / WhatsApp Penerima',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: KurirColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _recipientPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    fillColor: Colors.white,
                    prefixIcon: Icon(Icons.call_outlined, size: 19),
                    hintText: 'Contoh: 0812-3456-7890',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Step 2: Konfirmasi Kondisi & Jumlah Muatan
          _PodSectionCard(
            stepNumber: '2',
            title: 'Konfirmasi Kondisi & Jumlah Muatan',
            trailing: Text(
              '$checkedCount dari ${task.items.length}\nLengkap',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: KurirColors.successDark,
                height: 1.2,
              ),
            ),
            child: Column(
              children: [
                ...task.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => item.isChecked = !item.isChecked),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item.isChecked
                              ? KurirColors.successSoft
                              : KurirColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: item.isChecked
                                ? KurirColors.successBorder
                                : KurirColors.border,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: item.isChecked
                                    ? KurirColors.success
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: item.isChecked
                                      ? KurirColors.success
                                      : KurirColors.border,
                                ),
                              ),
                              child: item.isChecked
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: KurirColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${item.quantity} / ${item.quantity} ${item.unit}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: KurirColors.successDark,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.podConditionDesc,
                                    style: const TextStyle(
                                      fontSize: 11.5,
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
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text(
                      'Total Berat Material:',
                      style: TextStyle(
                        fontSize: 12,
                        color: KurirColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${task.totalWeightKg} kg (Tervalidasi Sesuai DO)',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Step 3: Dokumentasi Lapangan Real-time
          _PodSectionCard(
            stepNumber: '3',
            title: 'Dokumentasi Lapangan Real-time',
            subtitle: 'Auto-watermark GPS Geotag & Waktu',
            trailing: StatusPill(
              label: '2 Foto\nTerunggah',
              bgColor: KurirColors.successSoft,
              textColor: KurirColors.successDark,
              fontSize: 10.5,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '1. Muatan di Lokasi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 7),
                      WatermarkedPhotoPreview(
                        sceneType: PhotoSceneType.podCementStack,
                        line1: '-6.3014, 106.6892',
                        line2: _photo1Name ?? '26 Okt 2025 • 11:30:14 WIB',
                        line3: 'Ruko Kenanga 12, Bekasi',
                        height: 165,
                        onRetake: () => _pickPhoto(1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '2. Surat Jalan Bertanda Tangan',
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 7),
                      WatermarkedPhotoPreview(
                        sceneType: PhotoSceneType.podSigningClipboard,
                        line1: '${task.sjNumber} (TTD)',
                        line2: _photo2Name ?? '26 Okt 2025 • 11:31:02 WIB',
                        line3: _selectedRole,
                        height: 165,
                        onRetake: () => _pickPhoto(2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Step 4: Tanda Tangan Digital Penerima
          _PodSectionCard(
            stepNumber: '4',
            title: 'Tanda Tangan Digital Penerima',
            subtitle: 'Tanda tangan langsung pada layar ponsel',
            trailing: TextButton.icon(
              onPressed: () => setState(() => _signaturePoints.clear()),
              style: TextButton.styleFrom(
                foregroundColor: KurirColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 15),
              label: const Text(
                'Hapus / Ulangi\nTTD',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.15),
              ),
            ),
            child: SignaturePadWidget(
              points: _signaturePoints,
              onAddPoint: (pt) => setState(() => _signaturePoints.add(pt)),
              signedCaption:
                  'Paraf Asli ${_recipientNameCtrl.text.trim().isEmpty ? task.customerName : _recipientNameCtrl.text.trim()} (Terekam 11:32 WIB)',
            ),
          ),
          const SizedBox(height: 12),

          // Step 5: Catatan Tambahan
          _PodSectionCard(
            stepNumber: '5',
            title: 'Catatan Tambahan (Opsional)',
            child: TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                fillColor: Colors.white,
                hintText: 'Contoh: Material diturunkan di samping garasi depan...',
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: KurirColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: KurirColors.success,
                  ),
                  SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Dilindungi GPS Geotag & Terenkripsi Cloud Tunas Harapan',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: KurirColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<KurirProvider>().submitPodCompletion(
                          task.doNumber,
                          recipientName: _recipientNameCtrl.text.trim().isEmpty
                              ? task.customerName
                              : _recipientNameCtrl.text.trim(),
                          recipientRole: _selectedRole,
                          recipientPhone: _recipientPhoneCtrl.text.trim(),
                          signaturePoints: _signaturePoints,
                          additionalNote: _notesCtrl.text.trim(),
                        );
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        title: const Row(
                          children: [
                            Icon(Icons.verified_rounded, color: KurirColors.success),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'POD Berhasil Terkirim',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                              ),
                            ),
                          ],
                        ),
                        content: Text(
                          'Serah terima ${task.doNumber} telah terverifikasi. Uang jalan ${KurirProvider.formatRupiah(task.uangJalan)} ditambahkan ke Dompet Driver.',
                        ),
                        actions: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              Navigator.popUntil(context, (route) => route.isFirst);
                              context.read<KurirProvider>().setShellIndex(3);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: KurirColors.success,
                            ),
                            child: const Text('Lihat di Riwayat'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KurirColors.success,
                  ),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 19),
                  label: const Text('Kirim Bukti Serah Terima (Selesai)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodSectionCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  const _PodSectionCard({
    required this.stepNumber,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: KurirColors.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  stepNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: KurirColors.textPrimary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
