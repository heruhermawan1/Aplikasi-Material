import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../models/kurir_models.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'bukti_pod_screen.dart';
import 'navigasi_pengantaran_screen.dart';
import 'verifikasi_muat_screen.dart';

class DetailSuratJalanScreen extends StatelessWidget {
  final DeliveryTask task;

  const DetailSuratJalanScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Flexible(
                  child: Text(
                    'Detail Surat Jalan',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: task.shortCode,
                  bgColor: KurirColors.primarySoft,
                  textColor: KurirColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  fontSize: 11,
                ),
              ],
            ),
            Text(
              'No. Ref: ${task.doNumber}',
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
            onPressed: () => showContactActionSheet(
              context,
              name: task.adminName,
              role: 'Dispatcher ${task.storeShortName}',
              phone: task.adminPhone,
            ),
            icon: const Icon(Icons.headset_mic_outlined, size: 22),
          ),
          IconButton(
            onPressed: () => copyTextWithFeedback(
              context,
              '${task.doNumber} • ${task.customerName} (${task.address})',
              'Ringkasan Surat Jalan',
            ),
            icon: const Icon(Icons.share_outlined, size: 21),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // Origin Card
          Container(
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
                  children: [
                    Flexible(
                      child: StatusPill(
                        label: task.status == DeliveryTaskStatus.selesai
                            ? 'SELESAI DIKIRIM'
                            : task.status == DeliveryTaskStatus.dalamRute
                                ? 'DALAM PERJALANAN'
                                : 'SIAP MUAT DI PANGKALAN',
                        bgColor: task.status == DeliveryTaskStatus.selesai
                            ? KurirColors.successSoft
                            : KurirColors.primarySoft,
                        textColor: task.status == DeliveryTaskStatus.selesai
                            ? KurirColors.success
                            : KurirColors.primary,
                        showDot: true,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: KurirColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        task.status == DeliveryTaskStatus.selesai
                            ? (task.completedTime ?? 'Selesai')
                            : 'Batas: 11:30 WIB',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: KurirColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.store_mall_directory_outlined,
                        color: KurirColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PANGKALAN ARMADA',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: KurirColors.textSecondary,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            task.storeName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          Text(
                            task.storeBranch,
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
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.badge_outlined,
                        size: 18,
                        color: KurirColors.textSecondary,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ADMIN DISPATCH PENUGASAN',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                            Text(
                              task.adminName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => showContactActionSheet(
                          context,
                          name: task.adminName,
                          role: 'Admin Dispatch',
                          phone: task.adminPhone,
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          backgroundColor: Colors.white,
                        ),
                        icon: const Icon(
                          Icons.call_outlined,
                          size: 14,
                          color: KurirColors.primary,
                        ),
                        label: Text(
                          task.adminPhone,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: KurirColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Drop-Off Card + Mini Map
          Container(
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
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: KurirColors.primary,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'TUJUAN PENGANTARAN (DROP-OFF)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: '${task.distanceKm} km',
                      bgColor: KurirColors.primarySoft,
                      textColor: KurirColors.primary,
                      fontSize: 11,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.customerName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            task.customerRole,
                            style: const TextStyle(
                              fontSize: 12,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: KurirColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: KurirColors.border),
                      ),
                      child: Text(
                        'DO: ${task.doNumber}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  '${task.address} (${task.landmark})',
                  style: const TextStyle(
                    fontSize: 12.8,
                    color: KurirColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 11),

                // Amber special note
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: KurirColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.warningBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: KurirColors.warning,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 11.8,
                              color: Color(0xFF92400E),
                              height: 1.4,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Petunjuk Khusus Alamat: ',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: task.specialAddressNote),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showContactActionSheet(
                          context,
                          name: task.customerName,
                          role: task.customerRole,
                          phone: task.customerPhone,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KurirColors.primary,
                          side: const BorderSide(color: KurirColors.primaryBorder),
                        ),
                        icon: const Icon(Icons.call_outlined, size: 16),
                        label: const Text('Telepon Pelanggan', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Membuka WhatsApp ${task.customerName} (${task.customerPhone})',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KurirColors.success,
                          side: const BorderSide(color: KurirColors.successBorder),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                        label: const Text('WhatsApp', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                BekasiRouteMapWidget(
                  height: 148,
                  compact: true,
                  destinationTitle: 'Ruko Kenanga',
                  plateNumber: task.plateNumber,
                  onTapNavigation: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NavigasiPengantaranScreen(task: task),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Manifest Muatan Card
          Container(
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
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 17,
                      color: KurirColors.primary,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'MANIFEST MUATAN (${task.items.length} ITEM)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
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
                        'Total: ~${task.totalWeightKg} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...task.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: KurirColors.primarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.view_in_ar_rounded,
                            color: KurirColors.primary,
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 7,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: KurirColors.textPrimary,
                                    ),
                                  ),
                                  if (item.badgeText != null)
                                    StatusPill(
                                      label: item.badgeText!,
                                      bgColor: item.isAmberBadge
                                          ? KurirColors.warningSoft
                                          : KurirColors.surfaceAlt,
                                      textColor: item.isAmberBadge
                                          ? KurirColors.warning
                                          : KurirColors.textSecondary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      fontSize: 10,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Kategori: ${item.category} • ${item.specNote}',
                                style: const TextStyle(
                                  fontSize: 11.8,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.quantity} ${item.unit}  •  Berat: ${item.weightKg} kg',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: KurirColors.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.construction_rounded,
                        size: 16,
                        color: KurirColors.primary,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pastikan tali webbing terikat kencang pada bak armada pick-up.',
                          style: TextStyle(
                            fontSize: 11.8,
                            color: KurirColors.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Armada & Uang Jalan Cards
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            size: 15,
                            color: KurirColors.primary,
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'ARMADA PICK-UP',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.vehicleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      PlatNumberBadge(plate: task.plateNumber, lightStyle: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.payments_outlined,
                            size: 15,
                            color: KurirColors.success,
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'UANG JALAN KURIR',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        KurirProvider.formatRupiah(task.uangJalan),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.success,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Tunai Lunas saat serah terima',
                        style: TextStyle(
                          fontSize: 11,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progres Pengiriman Timeline
          Container(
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
                  children: [
                    const Icon(
                      Icons.alt_route_rounded,
                      size: 17,
                      color: KurirColors.primary,
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'PROGRES PENGIRIMAN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: 'On Track',
                      bgColor: KurirColors.successSoft,
                      textColor: KurirColors.success,
                      fontSize: 11,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...List.generate(task.timeline.length, (i) {
                  final step = task.timeline[i];
                  final isLast = i == task.timeline.length - 1;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          if (step.isCompleted)
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: KurirColors.success,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            )
                          else if (step.isCurrent)
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: KurirColors.primarySoft,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: KurirColors.primary,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: KurirColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            )
                          else
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: KurirColors.border,
                                shape: BoxShape.circle,
                              ),
                            ),
                          if (!isLast)
                            Container(
                              width: 2,
                              height: 36,
                              color: step.isCompleted
                                  ? KurirColors.success.withValues(alpha: 0.4)
                                  : KurirColors.border,
                            ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      step.title,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: step.isCurrent
                                            ? KurirColors.primary
                                            : step.isCompleted
                                                ? KurirColors.textPrimary
                                                : KurirColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  if (step.isCurrent)
                                    StatusPill(
                                      label: step.timeLabel,
                                      bgColor: KurirColors.primarySoft,
                                      textColor: KurirColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      fontSize: 10,
                                    )
                                  else
                                    Text(
                                      step.timeLabel,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: KurirColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                step.subtitle,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: KurirColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Driver: ${provider.driver.name} • NIK ${provider.driver.nik}',
              style: const TextStyle(fontSize: 11, color: KurirColors.textMuted),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                    if (task.status == DeliveryTaskStatus.perluDiantar) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VerifikasiMuatScreen(task: task),
                        ),
                      );
                    } else if (task.status == DeliveryTaskStatus.dalamRute) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NavigasiPengantaranScreen(task: task),
                        ),
                      );
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuktiPodScreen(task: task),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0064CC),
                  ),
                  icon: Icon(
                    task.status == DeliveryTaskStatus.perluDiantar
                        ? Icons.assignment_turned_in_outlined
                        : task.status == DeliveryTaskStatus.dalamRute
                            ? Icons.navigation_outlined
                            : Icons.verified_outlined,
                    size: 19,
                  ),
                  label: Text(
                    task.status == DeliveryTaskStatus.perluDiantar
                        ? 'Verifikasi Muatan di Toko & Berangkat'
                        : task.status == DeliveryTaskStatus.dalamRute
                            ? 'Buka Navigasi Pengantaran'
                            : 'Lihat Bukti Serah Terima (POD)',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Periksa fisik semen & besi sebelum armada jalan',
                style: TextStyle(
                  fontSize: 11,
                  color: KurirColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
