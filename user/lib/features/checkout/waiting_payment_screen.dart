import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:matrial_shared/matrial_shared.dart';
import '../../core/utils/currency_formatter.dart';

class WaitingPaymentScreen extends StatefulWidget {
  const WaitingPaymentScreen({super.key});

  @override
  State<WaitingPaymentScreen> createState() => _WaitingPaymentScreenState();
}

class _WaitingPaymentScreenState extends State<WaitingPaymentScreen> {
  // ── Countdown timer ────────────────────────────────────────────────────────
  late Timer _timer;
  int _secondsLeft = 23 * 3600 + 46 * 60 + 50; // 23:46:50

  static const _green = Color(0xFF16A34A);
  static const _greenL = Color(0xFFECFDF5);
  static const _bg = Color(0xFFF5F6FA);
  static const _border = Color(0xFFE5E7EB);
  static const _amber = Color(0xFFD97706);
  static const _amberL = Color(0xFFFFFBEB);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _timerText {
    final h = (_secondsLeft ~/ 3600).toString().padLeft(2, '0');
    final m = ((_secondsLeft % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$h : $m : $s';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> data = args is Map<String, dynamic>
        ? args
        : {'total': 3616000.0, 'payment': 'BCA Virtual Account'};

    final total = (data['total'] as double?) ?? 0.0;
    final subtotal = (data['subtotal'] as double?) ?? 0.0;
    final shippingCost = (data['shippingCost'] as double?) ?? 0.0;
    final shippingName = (data['shippingName'] as String?) ?? 'Kurir Toko';
    final userName = (data['userName'] as String?) ?? 'Penerima';
    final userAddress = (data['address'] as String?) ?? '-';
    final cartItems = (data['cartItems'] as List?) ?? [];
    final vaNumber = '8277 0812 8901 2345';
    final invNo = (data['orderNumber'] as String?) ??
        'INV/${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}/MPR/894120892';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
        title: const Text(
          'Menunggu Pembayaran',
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
              Icons.help_outline_rounded,
              color: Colors.black54,
              size: 22,
            ),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(
              Icons.more_vert_rounded,
              color: Colors.black54,
              size: 22,
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            const SizedBox(height: 14),

            // ── Batas waktu pembayaran ───────────────────────────────────
            _card(
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: _amberL,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.access_time_rounded,
                      color: _amber,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Batas Pembayaran',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        Text(
                          'Besok, 29 Okt 2024, 11:30 WIB',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Countdown
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _amberL,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _amber.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      _timerText,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: _amber,
                        letterSpacing: 1.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Detail Virtual Account ───────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // BCA badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF005BAA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BCA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'BCA Virtual Account',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _greenL,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: _green.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Text(
                          'Otomatis Terverifikasi',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Nama Akun: MATERIALKU',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Nomor VA
                  Text(
                    'Nomor Virtual Account',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vaNumber,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.5,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      _salinBtn(vaNumber, 'Nomor VA'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Proyek: Rumah Duren Sawit (Heru Hermawan)',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),

                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Total
                  Text(
                    'Total Pembayaran',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          CurrencyFormatter.format(total),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      _salinBtn(CurrencyFormatter.format(total), 'Total'),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Warning
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 14,
                          color: _amber,
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            'Transfer tepat sesuai tagihan agar transaksi otomatis terverifikasi sistem dalam hitungan detik tanpa perlu upload bukti transfer.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF92400E),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Detail Pesanan ───────────────────────────────────────────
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
                        'Detail Pesanan Proyek',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        invNo,
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.copy_outlined,
                        size: 12,
                        color: Color(0xFF9CA3AF),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Armada
                  Row(
                    children: [
                      const Icon(
                        Icons.local_shipping_outlined,
                        size: 14,
                        color: _green,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          shippingName,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _greenL,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Siap Kirim Besok',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const SizedBox(width: 20),
                      const Icon(
                        Icons.location_on_outlined,
                        size: 11,
                        color: _green,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          userAddress,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Produk dari keranjang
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
                          // Gambar produk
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
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '$qty $unit'
                                  '${weight > 0 ? ' (${(qty * weight).toStringAsFixed(0)} kg)' : ''}'
                                  ' • @ ${CurrencyFormatter.format(price)}/$unit',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[500],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  CurrencyFormatter.format(subtotalItem),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 4),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 10),

                  // Rincian biaya
                  if (shippingCost > 0)
                    _biayaRow(
                      'Ongkos Kirim $shippingName',
                      CurrencyFormatter.format(shippingCost),
                    ),
                  _biayaRow('Biaya Layanan', CurrencyFormatter.format(2000)),

                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFFF3F4F6)),
                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Tagihan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(total),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Petunjuk Pembayaran ──────────────────────────────────────
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Petunjuk Pembayaran',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),

                  // Tab metode
                  Row(
                    children: [
                      _metodeBadge('m-BCA (BCA Mobile)', true),
                      const SizedBox(width: 8),
                      _metodeBadge('KlikBCA (iBanking)', false),
                      const SizedBox(width: 8),
                      _metodeBadge('ATM', false),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Langkah-langkah
                  ...[
                    'Buka aplikasi BCA Mobile, pilih m-BCA dan masukkan Kode Akses.',
                    'Pilih menu m-Transfer > BCA Virtual Account.',
                    'Masukkan nomor Virtual Account: 8277 0812 8901 2345 lalu klik Send.',
                    'Periksa rincian: Pastikan nama tertera MATERIALKU – Proyek Heru Hermawan dengan total Rp 3.616.000.',
                    'Masukkan PIN m-BCA Anda. Transaksi selesai dan otomatis diverifikasi.',
                  ].asMap().entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: _green,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${e.key + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              e.value,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ── Butuh Bantuan ────────────────────────────────────────────
            _card(
              Row(
                children: [
                  const Icon(
                    Icons.headset_mic_outlined,
                    size: 20,
                    color: _green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Butuh Bantuan atau Faktur Pajak?',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'CS & Tim Logistik siap bantu 24/7',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/chat'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _greenL,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _green.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Text(
                        'Hubungi CS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _green,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),

      // ── Bottom bar ────────────────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        color: Colors.white,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final orderNo = data['orderNumber'] as String?;
                      if (orderNo != null) {
                        await SharedOrderStore.instance.updateStatus(
                          orderNo,
                          'Diproses',
                          note: 'Pembayaran dikonfirmasi oleh pelanggan',
                        );
                      }
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pembayaran terverifikasi! Pesanan diteruskan ke Admin.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text(
                      'Cek Status',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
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
                      '/order-detail-transaksi',
                      arguments: {
                        'orderNumber': data['orderNumber'] ?? invNo,
                        'invoice': invNo,
                        'total': total,
                        'subtotal': subtotal,
                        'shippingCost': shippingCost,
                        'shippingName': shippingName,
                        'status': 'Menunggu Pembayaran',
                        'cartItems': cartItems,
                        'userName': userName,
                        'userAddress': userAddress,
                        'payment': data['payment'],
                      },
                    ),
                    icon: const Icon(Icons.list_alt_rounded, size: 16),
                    label: const Text(
                      'Lihat Daftar Pesanan →',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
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
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => Navigator.pushReplacementNamed(context, '/home'),
              child: const Text(
                'Ubah Metode Pembayaran',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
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

  Widget _salinBtn(String text, String label) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: text));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label disalin'),
            duration: const Duration(seconds: 1),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _greenL,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _green.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.copy_outlined, size: 13, color: _green),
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
    );
  }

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

  Widget _biayaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _metodeBadge(String label, bool active) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? _green : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}
