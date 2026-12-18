import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'navigasi_pengantaran_screen.dart';

class VerifikasiMuatScreen extends StatefulWidget {
  final DeliveryTask task;

  const VerifikasiMuatScreen({super.key, required this.task});

  @override
  State<VerifikasiMuatScreen> createState() => _VerifikasiMuatScreenState();
}

class _VerifikasiMuatScreenState extends State<VerifikasiMuatScreen> {
  final _noteController = TextEditingController();
  bool _sopTerpal = true;
  bool _sopWebbing = true;
  bool _sopSuratJalan = true;
  String? _pickedImageName;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _retakeCargoPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null && mounted) {
        setState(() => _pickedImageName = picked.name);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Foto muatan diperbarui: ${picked.name}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Foto geotag muatan bak armada diperbarui'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final checkedItems = task.items.where((e) => e.isChecked).length;
    final allReady =
        checkedItems == task.items.length && _sopTerpal && _sopWebbing && _sopSuratJalan;

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        backgroundColor: KurirColors.primaryDark,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Verifikasi & Muat Barang',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${task.doNumber} • Truk Engkel (4R)',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => showContactActionSheet(
              context,
              name: task.foremanName,
              role: 'Mandor Gudang Muat',
              phone: task.foremanPhone,
            ),
            icon: const Icon(Icons.call_outlined, size: 21),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cocokkan seluruh jumlah barang fisik dengan Surat Jalan'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.help_outline_rounded, size: 21),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Stepper Banner
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: KurirColors.primary,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Tahap 1 dari 2: Pemuatan & Cek Fisik',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      'Tahap Berikut:\nPengantaran',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        color: KurirColors.textSecondary,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: const LinearProgressIndicator(
                    value: 0.5,
                    minHeight: 5,
                    backgroundColor: KurirColors.border,
                    valueColor: AlwaysStoppedAnimation(KurirColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: KurirColors.border),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                // Titik Pengambilan Card
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: KurirColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.storefront_outlined,
                              color: KurirColors.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'TITIK PENGAMBILAN\n(LOADING)',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: KurirColors.textSecondary,
                                          height: 1.25,
                                        ),
                                      ),
                                    ),
                                    StatusPill(
                                      label: 'Sedang Muat',
                                      bgColor: KurirColors.warningSoft,
                                      textColor: KurirColors.warning,
                                      fontSize: 11,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Toko Bangunan Tunas Harapan',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: KurirColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  task.loadingZone,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: KurirColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: KurirColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: KurirColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.call_outlined,
                              size: 16,
                              color: KurirColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${task.foremanName} (${task.foremanPhone})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Membuka chat dengan ${task.foremanName}...'),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: KurirColors.success,
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.chat_bubble_outline, size: 13),
                                label: const Text('Chat', style: TextStyle(fontSize: 11.5)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                onPressed: () => showContactActionSheet(
                                  context,
                                  name: task.foremanName,
                                  role: 'Mandor Gudang',
                                  phone: task.foremanPhone,
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0064CC),
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.call_rounded, size: 13),
                                label: const Text('Panggil', style: TextStyle(fontSize: 11.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Pemeriksaan Fisik Material Header
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pemeriksaan Fisik Material',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Cocokkan muatan fisik dengan Surat Jalan',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: '$checkedItems/${task.items.length} Item Sesuai',
                      icon: Icons.check_circle_outline_rounded,
                      bgColor: KurirColors.successSoft,
                      textColor: KurirColors.success,
                      borderColor: KurirColors.successBorder,
                      fontSize: 11,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                ...task.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: KurirColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: item.isChecked,
                                  activeColor: const Color(0xFF0064CC),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  onChanged: (v) =>
                                      setState(() => item.isChecked = v ?? false),
                                ),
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
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: KurirColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        StatusPill(
                                          label:
                                              '${item.verifiedCount}/${item.quantity} Sesuai',
                                          bgColor: item.verifiedCount == item.quantity
                                              ? KurirColors.successSoft
                                              : KurirColors.warningSoft,
                                          textColor: item.verifiedCount == item.quantity
                                              ? KurirColors.success
                                              : KurirColors.warning,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          fontSize: 10.5,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Surat Jalan: ${item.quantity} ${item.unit} (~${item.weightKg} kg)',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: KurirColors.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: item.isAmberBadge
                                            ? KurirColors.successSoft
                                            : KurirColors.surfaceAlt,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            item.isAmberBadge
                                                ? Icons.check_circle_outline_rounded
                                                : Icons.check_rounded,
                                            size: 14,
                                            color: item.isAmberBadge
                                                ? KurirColors.success
                                                : KurirColors.textSecondary,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              item.specNote,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: item.isAmberBadge
                                                    ? KurirColors.success
                                                    : KurirColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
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
                              const Expanded(
                                child: Text(
                                  'Hitung Muatan Masuk:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: KurirColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              _QtyButton(
                                icon: Icons.remove_rounded,
                                filled: false,
                                onTap: () {
                                  if (item.verifiedCount > 0) {
                                    setState(() => item.verifiedCount -= 1);
                                  }
                                },
                              ),
                              const SizedBox(width: 12),
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    color: KurirColors.textPrimary,
                                    fontSize: 14,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: '${item.verifiedCount} ',
                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                    ),
                                    TextSpan(
                                      text: item.unit == 'Batang' ? 'Btg' : item.unit,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: KurirColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              _QtyButton(
                                icon: Icons.add_rounded,
                                filled: true,
                                onTap: () {
                                  setState(() => item.verifiedCount += 1);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Total Weight & Capacity Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                  decoration: BoxDecoration(
                    color: KurirColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.primaryBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.hourglass_bottom_rounded,
                        size: 17,
                        color: KurirColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Total Muatan: ${task.totalWeightKg} kg',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: KurirColors.textPrimary,
                          ),
                        ),
                      ),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 12),
                          children: [
                            const TextSpan(
                              text: 'Kapasitas Bak: ',
                              style: TextStyle(color: KurirColors.textSecondary),
                            ),
                            TextSpan(
                              text: '${task.capacityPercent}% Terpakai',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: KurirColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Foto Muatan di Bak Armada
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Foto Muatan di Bak Armada',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: 'WAJIB',
                      bgColor: KurirColors.dangerSoft,
                      textColor: KurirColors.danger,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      fontSize: 10,
                    ),
                    const SizedBox(width: 8),
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 14,
                          color: KurirColors.success,
                        ),
                        SizedBox(width: 3),
                        Text(
                          '1/1 Foto Terlampir',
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
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    children: [
                      WatermarkedPhotoPreview(
                        sceneType: PhotoSceneType.loadingTruckBed,
                        line1: '${task.storeShortName} • Bak ${task.plateNumber}',
                        line2: _pickedImageName != null
                            ? 'Lampiran Baru: $_pickedImageName'
                            : '26 Okt 2025 • 10:42:18 WIB • Lat: -6.2146',
                        height: 175,
                        onRetake: _retakeCargoPhoto,
                      ),
                      const SizedBox(height: 9),
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            size: 15,
                            color: KurirColors.textMuted,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Foto terverifikasi jelas: material & plat lambung terlihat.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Checklist Keselamatan SOP Driver
                const Text(
                  'Checklist Keselamatan SOP Driver',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    children: [
                      _SopCheckTile(
                        value: _sopTerpal,
                        onChanged: (v) => setState(() => _sopTerpal = v),
                        text: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12.5,
                              color: KurirColors.textPrimary,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: 'Terpal anti air terpasang rapat ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: 'dan tidak berkibar'),
                            ],
                          ),
                        ),
                      ),
                      _SopCheckTile(
                        value: _sopWebbing,
                        onChanged: (v) => setState(() => _sopWebbing = v),
                        text: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12.5,
                              color: KurirColors.textPrimary,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: 'Tali pengikat webbing ratchet ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: 'kencang & terkunci'),
                            ],
                          ),
                        ),
                      ),
                      _SopCheckTile(
                        value: _sopSuratJalan,
                        onChanged: (v) => setState(() => _sopSuratJalan = v),
                        text: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12.5,
                              color: KurirColors.textPrimary,
                              height: 1.35,
                            ),
                            children: [
                              TextSpan(
                                text: 'Surat Jalan ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: 'fisik ('),
                              TextSpan(
                                text: '3 rangkap',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: ') sudah '),
                              TextSpan(
                                text: 'diterima ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: 'dari mandor'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Catatan Kendala Muatan
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: KurirColors.textPrimary,
                    ),
                    children: [
                      TextSpan(text: 'Catatan Kendala Muatan '),
                      TextSpan(
                        text: '(Opsional)',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText:
                        'Contoh: Muatan semen terlindung terpal ganda, 1 sak ada debu luar normal...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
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
                  Icon(
                    allReady ? Icons.check_circle_outline : Icons.info_outline,
                    size: 16,
                    color: allReady ? KurirColors.success : KurirColors.warning,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      allReady
                          ? 'Fisik & Dokumen Siap'
                          : 'Lengkapi Checklist SOP & Material',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: allReady ? KurirColors.success : KurirColors.warning,
                      ),
                    ),
                  ),
                  Text(
                    'Tujuan: ${task.customerName}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: allReady
                      ? () {
                          context.read<KurirProvider>().confirmLoadingAndDepart(
                                task.doNumber,
                                constraintNote: _noteController.text.trim(),
                              );
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NavigasiPengantaranScreen(task: task),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0064CC),
                  ),
                  icon: const Icon(Icons.local_shipping_outlined, size: 19),
                  label: const Text('Konfirmasi & Berangkat Antar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _QtyButton({
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: filled ? const Color(0xFF0064CC) : KurirColors.surfaceAlt,
          shape: BoxShape.circle,
          border: filled ? null : Border.all(color: KurirColors.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: filled ? Colors.white : KurirColors.textPrimary,
        ),
      ),
    );
  }
}

class _SopCheckTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget text;

  const _SopCheckTile({
    required this.value,
    required this.onChanged,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: value,
                activeColor: const Color(0xFF0064CC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: text),
          ],
        ),
      ),
    );
  }
}
