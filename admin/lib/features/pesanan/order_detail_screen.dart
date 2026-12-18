import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/admin_theme.dart';
import '../../models/order.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderNo;
  const OrderDetailScreen({super.key, required this.orderNo});

  static const _orange = Color(0xFFE85D04);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _blue = Color(0xFF2563EB);
  static const _border = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final order = admin.findOrder(orderNo);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: const Center(child: Text('Pesanan tidak ditemukan')),
      );
    }

    final bisaDiproses = order.status != 'Selesai' && order.status != 'Batal';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AdminTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pesanan ${order.no}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AdminTheme.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Kartu status ─────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        order.no,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: order.statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order.status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: order.statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    order.customer,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  Text(
                    order.customerDesc,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const Divider(height: 24, color: Color(0xFFF3F4F6)),
                  _row('Waktu', order.timeLabel),
                  _row('Barang', order.items),
                  _row('Nilai', fmtRp(order.total)),
                  _row('Pembayaran', order.payment),
                  _row('Armada', order.armada ?? 'Belum ditugaskan'),
                  _row('Lokasi/Info', order.location),
                  _row('Kontak', order.phone),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Aksi ──────────────────────────────────────────────────
            if (bisaDiproses) ...[
              _actionBtn(
                context,
                icon: Icons.autorenew_rounded,
                label: 'Ubah Status Pesanan',
                color: _orange,
                onTap: () => _showStatusDialog(context, order),
              ),
              const SizedBox(height: 10),
              _actionBtn(
                context,
                icon: Icons.local_shipping_rounded,
                label: order.armada == null ? 'Tugaskan Armada' : 'Ganti Armada',
                color: _blue,
                onTap: () => showAssignArmadaSheet(context, order.no),
              ),
              const SizedBox(height: 10),
              _actionBtn(
                context,
                icon: Icons.gps_fixed_rounded,
                label: 'Lacak GPS Pengiriman',
                color: _green,
                onTap: () => showTrackingDialog(context, order),
              ),
              const SizedBox(height: 10),
              _actionBtn(
                context,
                icon: Icons.chat_rounded,
                label: 'Salin Kontak WhatsApp Pelanggan',
                color: _green,
                onTap: () => copyText(context, order.phone, 'Nomor pelanggan'),
              ),
              const SizedBox(height: 10),
              _actionBtn(
                context,
                icon: Icons.receipt_rounded,
                label: 'Cetak / Salin Invoice',
                color: const Color(0xFF111827),
                onTap: () {
                  final text = 'INVOICE ${order.no}\n'
                      'Pelanggan: ${order.customer} (${order.customerDesc})\n'
                      'Barang: ${order.items}\nTotal: ${fmtRp(order.total)}\n'
                      'Pembayaran: ${order.payment} · Status: ${order.status}';
                  copyText(context, text, 'Invoice');
                },
              ),
              const SizedBox(height: 10),
              _actionBtn(
                context,
                icon: Icons.cancel_outlined,
                label: 'Batalkan Pesanan',
                color: _red,
                onTap: () => _confirmCancel(context, order.no),
              ),
            ] else ...[
              _actionBtn(
                context,
                icon: Icons.receipt_rounded,
                label: 'Cetak / Salin Invoice',
                color: const Color(0xFF111827),
                onTap: () {
                  final text = 'INVOICE ${order.no}\n'
                      'Pelanggan: ${order.customer}\nBarang: ${order.items}\n'
                      'Total: ${fmtRp(order.total)} · Status: ${order.status}';
                  copyText(context, text, 'Invoice');
                },
              ),
              const SizedBox(height: 10),
              Text(
                order.status == 'Batal'
                    ? 'Pesanan ini dibatalkan dan tidak bisa diproses lagi.'
                    : 'Pesanan selesai. Terima kasih!',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AdminTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Future<void> _showStatusDialog(BuildContext context, AdminOrder order) async {
    final opsi = ['Menunggu', 'Diproses', 'Siap Muat', 'Dikirim', 'Selesai'];

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Ubah Status Pesanan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ),
            ...opsi.map(
              (s) => ListTile(
                leading: Icon(
                  s == order.status
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: s == order.status ? _green : Colors.grey,
                ),
                title: Text(s, style: const TextStyle(fontSize: 14)),
                onTap: () {
                  final admin = context.read<AdminProvider>();
                  admin.updateOrderStatus(order.no, s);
                  Navigator.pop(ctx);
                  if (s == 'Siap Muat') {
                    admin.setTabIndex(0);
                    Navigator.pop(context);
                    snack(
                      context,
                      'Status ${order.no} diubah ke Siap Muat & dipindahkan ke Beranda Admin',
                    );
                  } else {
                    snack(context, 'Status ${order.no} diubah menjadi $s');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, String orderNo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text(
          'Pesanan akan ditandai Batal dan tidak bisa diproses lagi.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<AdminProvider>().updateOrderStatus(orderNo, 'Batal');
    if (context.mounted) {
      snack(context, 'Pesanan $orderNo dibatalkan');
      Navigator.pop(context);
    }
  }
}
