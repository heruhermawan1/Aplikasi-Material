import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matrial_shared/matrial_shared.dart';
import 'package:provider/provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/surat_jalan_pdf.dart';
import '../../providers/app_provider.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  bool _ensuredSync = false;

  static const _green = Color(0xFF16A34A);
  static const _greenL = Color(0xFFECFDF5);
  static const _bg = Color(0xFFF3F4F6);
  static const _border = Color(0xFFE5E7EB);
  static const _amber = Color(0xFFD97706);
  static const _amberL = Color(0xFFFFFBEB);
  static const _blue = Color(0xFF2563EB);
  static const _blueL = Color(0xFFEFF6FF);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ensuredSync) return;
    _ensuredSync = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! Map<String, dynamic>) return;

    final orderNo =
        (args['orderNumber'] as String?) ?? (args['invoice'] as String?);
    if (orderNo == null || orderNo.isEmpty) return;

    // Pastikan pesanan dengan status Menunggu terkirim ke SharedOrderStore (Admin)
    final existing = SharedOrderStore.instance.findByOrderNumber(orderNo);
    if (existing == null) {
      final rawItems = (args['cartItems'] as List?) ?? [];
      if (rawItems.isEmpty) return;
      final provider = context.read<AppProvider>();
      final now = DateTime.now();
      final items = rawItems.map((item) {
        final m = item as Map;
        final qty = (m['qty'] as num?)?.toInt() ?? 1;
        final price = (m['price'] as num?)?.toDouble() ?? 0;
        final sub = (m['subtotal'] as num?)?.toDouble() ?? (price * qty);
        return SharedOrderItem(
          productId: (m['productId'] ?? m['name'] ?? '').toString(),
          name: (m['name'] ?? 'Material').toString(),
          quantity: qty,
          unit: (m['unit'] ?? 'pcs').toString(),
          price: price,
          subtotal: sub,
          weightKg: (m['weight'] as num?)?.toDouble() ?? 1.0,
          imageUrl: m['imageUrl']?.toString(),
        );
      }).toList();
      final total = (args['total'] as num?)?.toDouble() ?? 0;
      final subtotal = (args['subtotal'] as num?)?.toDouble() ?? total;
      final shippingCost = (args['shippingCost'] as num?)?.toDouble() ?? 0;
      final customerName =
          (args['userName'] as String?)?.isNotEmpty == true
              ? args['userName'] as String
              : provider.userName;
      final customerAddress =
          (args['userAddress'] as String?)?.isNotEmpty == true
              ? args['userAddress'] as String
              : provider.userAddress;

      SharedOrderStore.instance.createOrder(
        SharedOrder(
          id: orderNo,
          orderNumber: orderNo,
          doNumber: '#DO-$orderNo',
          sjNumber: 'SJ-$orderNo',
          customerName: customerName,
          customerPhone: provider.userPhone,
          customerAddress: customerAddress,
          items: items,
          subtotal: subtotal,
          shippingCost: shippingCost,
          serviceFee: 2000,
          total: total,
          paymentMethod: (args['payment'] as String?) ?? 'Transfer Bank',
          shippingMethod: (args['shippingName'] as String?) ?? 'Kurir Toko',
          status: 'Menunggu',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppProvider>();
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> data = args is Map<String, dynamic> ? args : {};

    final orderKey =
        (data['orderNumber'] as String?) ?? (data['invoice'] as String?);
    final liveOrder = orderKey != null
        ? SharedOrderStore.instance.findByOrderNumber(orderKey)
        : null;

    final invoiceNo =
        liveOrder?.orderNumber ??
        data['invoice'] as String? ??
        'INV/20241028/MPR/894120892';
    final total = liveOrder?.total ?? (data['total'] as double?) ?? 0.0;
    final shippingCost =
        liveOrder?.shippingCost ?? (data['shippingCost'] as double?) ?? 0.0;
    final shippingName =
        liveOrder?.shippingMethod ??
        data['shippingName'] as String? ??
        'Kurir Toko';
    final status =
        liveOrder?.status ??
        (data['status'] as String? ?? 'Menunggu Pembayaran');
    final cartItems = liveOrder != null
        ? liveOrder.items
              .map(
                (i) => {
                  'name': i.name,
                  'qty': i.quantity,
                  'unit': i.unit,
                  'weight': i.weightKg,
                  'price': i.price,
                  'subtotal': i.subtotal,
                  'imageUrl': i.imageUrl,
                },
              )
              .toList()
        : (data['cartItems'] as List?) ?? [];
    final userName =
        liveOrder?.customerName ?? data['userName'] as String? ?? 'Penerima';
    final userAddress =
        liveOrder?.customerAddress ?? data['userAddress'] as String? ?? '-';
    final payment =
        liveOrder?.paymentMethod ??
        data['payment'] as String? ??
        'BCA Virtual Account';
    final isPaid = status != 'Menunggu Pembayaran' && status != 'Menunggu';
    final statusBadgeText = switch (status) {
      'Menunggu Pembayaran' || 'Menunggu' => 'MENUNGGU',
      'Diproses' => 'DIPROSES',
      'Siap Muat' => 'SIAP MUAT',
      'Dalam Rute' || 'Dikirim' => 'DIKIRIM',
      'Selesai' => 'SELESAI',
      'Batal' || 'Dibatalkan' => 'BATAL',
      _ => status.toUpperCase(),
    };

    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            const SizedBox(height: 14),

            // ── Header Pembayaran ────────────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _greenL,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: _green,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isPaid
                                  ? 'Pembayaran Berhasil'
                                  : 'Menunggu Konfirmasi Admin',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              '$payment • ${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isPaid ? _greenL : const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isPaid
                                ? _green.withValues(alpha: 0.3)
                                : const Color(
                                    0xFFD97706,
                                  ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          statusBadgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: isPaid ? _green : const Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),
                  Text(
                    'NOMOR INVOICE',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          invoiceNo,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: invoiceNo));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Invoice disalin'),
                              duration: Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _greenL,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _green.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.copy_outlined,
                                size: 12,
                                color: _green,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Salin',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Status Pengiriman ────────────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        size: 16,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Status Pengiriman',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _blueL,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _blue.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: _blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Text(
                              'Dalam Perjalanan',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estimasi Tiba: Hari ini, 12:45 WIB',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 14),

                  // Timeline pengiriman
                  _timelineItem(
                    true,
                    '1. Pembayaran Diterima',
                    '11:35 WIB',
                    'Dana lunas terverifikasi via Virtual Account resmi.',
                    null,
                  ),
                  _timelineItem(
                    true,
                    '2. Disiapkan oleh Kurir',
                    '11:42 WIB',
                    '50 sak semen lolos QC & dimuat di Hub Kalimalang.',
                    null,
                  ),
                  _timelineItem(
                    false,
                    '3. Armada Truk Menuju Lokasi',
                    '12:45 WIB',
                    'Truk Engkel B 9421 KTY meluncur via Jl. Raden Inten II menuju lokasi proyek Anda.',
                    'Sedang\nJalan',
                  ),
                  _timelineItemLast(
                    '4. Pesanan Diterima',
                    'Tahap Selanjutnya',
                    'Pemeriksaan fisik sak semen utuh & tanda tangan digital BAST.',
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 12),

                  // Info supir
                  Row(
                    children: [
                      // Avatar supir
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          shape: BoxShape.circle,
                          border: Border.all(color: _border),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 26,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Kurir Toko MATERIALKU',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: _green,
                                ),
                              ],
                            ),
                            Text(
                              shippingName,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                            Text(
                              'Toko MATERIALKU',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Tombol kontak
                      _contactBtn(Icons.phone_rounded, () {}),
                      const SizedBox(width: 8),
                      _contactBtn(
                        Icons.chat_outlined,
                        () => Navigator.pushNamed(context, '/chat'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Rincian Pesanan ──────────────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 16,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Rincian Pesanan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _blueL,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          '3 Layanan',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Label material
                  Text(
                    'Material Utama',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Produk
                  // Produk dari cart
                  ...cartItems.map<Widget>((item) {
                    final m = item as Map;
                    final name = m['name'] as String? ?? '-';
                    final qty = m['qty'] as int? ?? 1;
                    final unit = m['unit'] as String? ?? 'pcs';
                    final price = (m['price'] as double?) ?? 0.0;
                    final subtotalItem = (m['subtotal'] as double?) ?? 0.0;
                    final weight = (m['weight'] as double?) ?? 0.0;
                    final imgUrl = m['imageUrl'] as String? ?? '';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imgUrl.startsWith('assets/')
                                ? Image.asset(
                                    imgUrl,
                                    width: 46,
                                    height: 46,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _imgPlaceholder(),
                                  )
                                : (imgUrl.isNotEmpty
                                      ? Image.network(
                                          imgUrl,
                                          width: 46,
                                          height: 46,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _imgPlaceholder(),
                                        )
                                      : _imgPlaceholder()),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$qty $unit'
                                  '${weight > 0 ? ' • Total Bobot: ${(qty * weight / 1000).toStringAsFixed(1)} Ton' : ''}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                  ),
                                ),
                                Text(
                                  '${CurrencyFormatter.format(price)}/$unit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormatter.format(subtotalItem),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Layanan
                  if (shippingCost > 0) ...[
                    _layananRow(
                      Icons.local_shipping_outlined,
                      'Ongkos Kirim $shippingName',
                      CurrencyFormatter.format(shippingCost),
                    ),
                    const SizedBox(height: 8),
                  ],
                  _layananRow(
                    Icons.receipt_outlined,
                    'Biaya Layanan',
                    CurrencyFormatter.format(2000),
                  ),

                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            CurrencyFormatter.format(total),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Termasuk PPN 11%',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Dokumen BAST ─────────────────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 16,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Dokumen Surat Jalan & BAST',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {},
                        child: const Text(
                          'PDF Siap Cetak',
                          style: TextStyle(
                            fontSize: 11,
                            color: _green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tunjukkan kode verifikasi & barcode Surat Jalan pada supir saat armada tiba di lokasi proyek.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () async {
                      await SuratJalanPdf.previewAndPrint(
                        context: context,
                        nomorSJ:
                            'SJ/RJG/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}',
                        nomorBAST:
                            'BAST/RJG/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}',
                        tanggal:
                            '${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year}',
                        namaPenerima: userName,
                        alamatPenerima: userAddress,
                        teleponPenerima: '-',
                        namaSopir: 'Kurir Toko MATERIALKU',
                        kendaraan: shippingName,
                        materials: cartItems.map<Map<String, String>>((item) {
                          final m = item as Map;
                          return {
                            'nama': m['name'] as String? ?? '-',
                            'jumlah': '${m['qty'] ?? 1}',
                            'satuan': m['unit'] as String? ?? 'pcs',
                            'kondisi': 'Baik',
                            'keterangan': '',
                          };
                        }).toList(),
                        totalHarga: total,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _greenL,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _green.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.download_rounded,
                            size: 16,
                            color: _green,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Unduh Surat Jalan & BAST Resmi',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Instruksi lapangan
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _amberL,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _amber.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: _amber,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Instruksi Lapangan Mandor',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '"Portal penerimaan buka jam 06:00 – 21:00 WIB. Truk engkel muat masuk sampai garasi/semen. Mandor lapangan (Pak Dani) stand by di lokasi."',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF92400E),
                                  height: 1.4,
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
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),

      // ── Bottom bar ─────────────────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        color: Colors.white,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/chat'),
                icon: const Icon(
                  Icons.headset_mic_outlined,
                  size: 16,
                  color: Colors.black87,
                ),
                label: const Text(
                  'Bantuan CS',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/tracking',
                  arguments: {
                    'invoice': invoiceNo,
                    'total': total,
                    'cartItems': cartItems,
                    'userName': userName,
                    'userAddress': userAddress,
                    'shippingName': shippingName,
                  },
                ),
                icon: const Icon(
                  Icons.gps_fixed_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text(
                  'Lacak Armada Live',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: Colors.black87,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Detail Transaksi',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(
            Icons.share_outlined,
            color: Colors.black54,
            size: 22,
          ),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(
            Icons.help_outline_rounded,
            color: Colors.black54,
            size: 22,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  // ── Timeline item ───────────────────────────────────────────────────────────
  Widget _timelineItem(
    bool done,
    String title,
    String time,
    String desc,
    String? badge,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? _green : const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: done ? _green : _border, width: 2),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      )
                    : Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: _border,
                          shape: BoxShape.circle,
                        ),
                      ),
              ),
              Container(
                width: 2,
                height: 36,
                color: done
                    ? _green.withValues(alpha: 0.3)
                    : const Color(0xFFF3F4F6),
              ),
            ],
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
                        title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: done ? Colors.black87 : Colors.grey[600],
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _amberL,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _amber.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          badge,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: _amber,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      time,
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineItemLast(String title, String timeLabel, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
                border: Border.all(color: _border, width: 2),
              ),
              child: Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: _border,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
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
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                  Text(
                    timeLabel,
                    style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[400],
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  Widget _imgPlaceholder() {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        color: Color(0xFFCBD5E1),
        size: 22,
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Ags',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[m];
  }

  Widget _card(Widget child) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _layananRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _contactBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: _greenL,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _green.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, size: 18, color: _green),
      ),
    );
  }
}
