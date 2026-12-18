import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/kurir_theme.dart';
import '../providers/kurir_provider.dart';
import '../widgets/kurir_widgets.dart';
import 'detail_surat_jalan_screen.dart';
import 'lapor_masalah_screen.dart';
import 'sop_keselamatan_screen.dart';
import 'verifikasi_muat_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KurirProvider>();
    final driver = provider.driver;
    final task = provider.primaryAssignment;
    final todayHistory = provider.todayCompletedTasks;
    final tripRatio = (driver.tripsToday / driver.targetTripsToday).clamp(0.0, 1.0);
    final remainingTrips =
        (driver.targetTripsToday - driver.tripsToday).clamp(0, driver.targetTripsToday);

    return Scaffold(
      backgroundColor: KurirColors.bg,
      appBar: AppBar(
        toolbarHeight: 66,
        titleSpacing: 16,
        title: Row(
          children: [
            const DriverAvatar(size: 40),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MyDriver Express',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: KurirColors.textPrimary,
                    ),
                  ),
                  Text(
                    driver.storeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: KurirColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () => _showNotificationSheet(context),
                icon: const Icon(Icons.notifications_none_rounded, size: 24),
              ),
              Positioned(
                right: 11,
                top: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: KurirColors.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () => _showQuickHelpSheet(context),
            icon: const Icon(Icons.help_outline_rounded, size: 23),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          // Status Ready Toggle Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: provider.isReadyForDispatch
                        ? KurirColors.success
                        : KurirColors.textMuted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.isReadyForDispatch
                            ? 'Status: Siap Terima Tugas Admin'
                            : 'Status: Istirahat / Off Dispatch',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        provider.isReadyForDispatch
                            ? 'Tersambung ke Dispatch Toko (Standby Pangkalan)'
                            : 'Aktifkan toggle untuk menerima surat jalan baru',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: KurirColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: provider.isReadyForDispatch,
                  activeTrackColor: KurirColors.success,
                  activeThumbColor: Colors.white,
                  onChanged: provider.toggleReadyForDispatch,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Dompet Driver & Target Trip Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: KurirColors.border),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Dompet Driver',
                          style: TextStyle(
                            fontSize: 12,
                            color: KurirColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          KurirProvider.formatRupiah(driver.walletBalance),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: KurirColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => _showWithdrawModal(context, provider),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Tarik Dana',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: KurirColors.primary,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: KurirColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const VerticalDivider(
                    width: 24,
                    thickness: 1,
                    color: KurirColors.border,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'Target Trip Hari Ini',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: KurirColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${driver.tripsToday}/${driver.targetTripsToday}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: tripRatio,
                            minHeight: 7,
                            backgroundColor: KurirColors.border,
                            valueColor: const AlwaysStoppedAnimation(KurirColors.primary),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          remainingTrips > 0
                              ? '$remainingTrips trip lagi dapat bonus ${KurirProvider.formatRupiah(driver.bonusAmount)}'
                              : 'Target tercapai! Bonus ${KurirProvider.formatRupiah(driver.bonusAmount)} aktif',
                          style: const TextStyle(
                            fontSize: 11,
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
          const SizedBox(height: 18),

          // Section Header: Penugasan dari Admin Dispatch Toko
          Row(
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 18,
                color: KurirColors.primary,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Penugasan dari Admin Dispatch Toko',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KurirColors.textPrimary,
                  ),
                ),
              ),
              StatusPill(
                label: '1 Tugas Baru',
                bgColor: KurirColors.primarySoft,
                textColor: KurirColors.primary,
                fontSize: 11,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Main Assignment Card
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: KurirColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        task.doNumber,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KurirColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => copyTextWithFeedback(
                        context,
                        task.doNumber,
                        'Nomor DO',
                      ),
                      child: const Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: KurirColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: StatusPill(
                          label: 'Pangkalan Tetap',
                          bgColor: KurirColors.primarySoft,
                          textColor: KurirColors.primary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Origin store box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: KurirColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 19,
                        color: KurirColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              fontSize: 12,
                              color: KurirColors.textSecondary,
                              height: 1.35,
                            ),
                            children: [
                              const TextSpan(text: 'Muat di Toko Pangkalan:\n'),
                              TextSpan(
                                text: task.storeShortName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Admin:',
                            style: TextStyle(
                              fontSize: 11,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                          Text(
                            task.adminName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Drop-off Destination box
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: KurirColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                            const SizedBox(width: 7),
                            const Expanded(
                              child: Text(
                                'TUJUAN PENGANTARAN (DROP-OFF)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: KurirColors.textSecondary,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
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
                              child: Text(
                                task.etaLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: KurirColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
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
                            Text(
                              '${task.distanceKm} km',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          task.address,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: KurirColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Detail Muatan Material Box
                Container(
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
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            size: 16,
                            color: KurirColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'Detail Muatan Material',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: KurirColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            'Total: ~${_formatKg(task.totalWeightKg)} kg',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...task.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '• ${item.quantity} ${item.unit} ${item.name}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: KurirColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '${_formatKg(item.weightKg)} kg',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: KurirColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 14, color: KurirColors.border),
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: KurirColors.textSecondary,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Catatan: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(text: task.driverAccessNote),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Action Buttons Row
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => showContactActionSheet(
                        context,
                        name: task.adminName,
                        role: 'Admin Dispatch ${task.storeShortName}',
                        phone: task.adminPhone,
                      ),
                      icon: const Icon(
                        Icons.call_outlined,
                        size: 17,
                        color: KurirColors.primary,
                      ),
                      label: const Text('Hubungi'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => VerifikasiMuatScreen(task: task),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KurirColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                        label: const Text(
                          'Terima & Proses Muat Barang',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, height: 1.2),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Riwayat Hari Ini Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Riwayat Hari Ini (${todayHistory.length + 3})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: KurirColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: () => provider.setShellIndex(3),
                child: const Row(
                  children: [
                    Text(
                      'Selengkapnya',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: KurirColors.primary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: KurirColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...todayHistory.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailSuratJalanScreen(task: item),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: KurirColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.doNumber,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: KurirColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(
                            label: 'Selesai',
                            bgColor: KurirColors.successSoft,
                            textColor: KurirColors.success,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2.5,
                            ),
                            fontSize: 10.5,
                          ),
                          const Spacer(),
                          Text(
                            item.etaLabel,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: KurirColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.customerName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: KurirColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '+${KurirProvider.formatRupiah(item.uangJalan)}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: KurirColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item.itemsSummary} • Tunai Lunas',
                        style: const TextStyle(
                          fontSize: 12,
                          color: KurirColors.textSecondary,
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
    );
  }

  String _formatKg(int kg) {
    final str = kg.toString();
    if (str.length <= 3) return str;
    return '${str.substring(0, str.length - 3)}.${str.substring(str.length - 3)}';
  }

  void _showWithdrawModal(BuildContext context, KurirProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tarik Dana Dompet Driver',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Saldo tersedia: ${KurirProvider.formatRupiah(provider.driver.walletBalance)}',
              style: const TextStyle(color: KurirColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: KurirColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KurirColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_rounded, color: KurirColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'BCA • 7180-4412-90 a.n. ${provider.driver.name}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: provider.driver.walletBalance >= 100000
                    ? () {
                        provider.withdrawWallet(100000);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Penarikan Rp 100.000 berhasil diproses ke rekening BCA',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    : null,
                child: const Text('Tarik Rp 100.000 Sekarang'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifikasi Dispatch Toko',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: KurirColors.primarySoft,
                child: Icon(Icons.assignment_turned_in_rounded, color: KurirColors.primary),
              ),
              title: const Text(
                'Surat Jalan Baru #DO-261025-014',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: const Text('Pak Hendra menugaskan muatan 20 Sak Semen + 10 Btg Besi'),
              trailing: const Text('Baru', style: TextStyle(color: KurirColors.primary, fontWeight: FontWeight.w700, fontSize: 11)),
              onTap: () => Navigator.pop(ctx),
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: KurirColors.successSoft,
                child: Icon(Icons.verified_rounded, color: KurirColors.success),
              ),
              title: const Text(
                'POD #DO-261025-012 Terverifikasi',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: const Text('Uang jalan Rp 45.000 masuk ke Dompet Driver'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pusat Bantuan Cepat Driver',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.health_and_safety_outlined, color: KurirColors.primary),
              title: const Text('SOP & Keselamatan Kerja K3'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SopKeselamatanScreen()),
                );
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.report_problem_outlined, color: KurirColors.danger),
              title: const Text('Laporkan Masalah Teknis / Jalan'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LaporMasalahScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
