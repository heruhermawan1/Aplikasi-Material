import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/mk_button.dart';
import '../../models/cart_model.dart';
import '../../providers/app_provider.dart';
import '../../providers/mock_data.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String? _appliedVoucher;
  String _deliveryMode = 'kirim'; // 'kirim' | 'ambil'

  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _bg = Color(0xFFF3F4F6);
  static const _border = Color(0xFFE5E7EB);

  String _fmt(double v) => CurrencyFormatter.format(v);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cartItems = provider.cartItems;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── AppBar ─────────────────────────────────────────────────────
            _buildAppBar(cartItems.length),

            Expanded(
              child: cartItems.isEmpty
                  ? _buildEmpty(context)
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          const SizedBox(height: 14),

                          // ── Delivery toggle ───────────────────────────────
                          _buildDeliveryToggle(),
                          const SizedBox(height: 14),

                          // ── Cart items ────────────────────────────────────
                          ...cartItems.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildCartCard(context, item, provider),
                            ),
                          ),

                          // ── Kupon ─────────────────────────────────────────
                          _buildKuponSection(context),
                          const SizedBox(height: 12),

                          // ── Ringkasan Belanja ─────────────────────────────
                          _buildRingkasan(provider),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
            ),

            // ── Bottom checkout bar ────────────────────────────────────────
            if (cartItems.isNotEmpty) _buildBottomBar(context, provider),
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  Widget _buildAppBar(int count) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          // Brand row
          Row(
            children: [
              const Text(
                'MATERIALKU',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: _green,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Colors.black87,
                  size: 22,
                ),
                onPressed: () {},
              ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: _green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Title row
          Row(
            children: [
              const Text(
                'Keranjang Belanja',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$count Jenis Material',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Delivery toggle ────────────────────────────────────────────────────────
  Widget _buildDeliveryToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          // Kirim
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _deliveryMode = 'kirim'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _deliveryMode == 'kirim' ? _green : Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 16,
                      color: _deliveryMode == 'kirim'
                          ? Colors.white
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Kirim ke Lokasi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _deliveryMode == 'kirim'
                            ? Colors.white
                            : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Ambil
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _deliveryMode = 'ambil'),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _deliveryMode == 'ambil' ? _green : Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.store_outlined,
                      size: 16,
                      color: _deliveryMode == 'ambil'
                          ? Colors.white
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Ambil di Toko',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _deliveryMode == 'ambil'
                            ? Colors.white
                            : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Cart item card ─────────────────────────────────────────────────────────
  Widget _buildCartCard(
    BuildContext context,
    CartItem item,
    AppProvider provider,
  ) {
    final p = item.product;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox
          GestureDetector(
            onTap: () => provider.toggleCartItemSelected(p.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: item.isSelected ? _green : Colors.transparent,
                border: Border.all(
                  color: item.isSelected ? _green : _border,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: item.isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 10),

          // Gambar produk
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  p.imageUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              // Unit badge
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    p.unit,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Info + qty
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => provider.updateCartQuantity(p.id, 0),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Per ${p.unit}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _fmt(p.finalPrice),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _green,
                      ),
                    ),
                    // Qty selector
                    Row(
                      children: [
                        _qtyBtn(
                          icon: Icons.remove_rounded,
                          onTap: () => provider.updateCartQuantity(
                            p.id,
                            item.quantity - 1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        _qtyBtn(
                          icon: Icons.add_rounded,
                          onTap: () => provider.updateCartQuantity(
                            p.id,
                            item.quantity + 1,
                          ),
                          filled: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn({
    required IconData icon,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: filled ? _green : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: filled ? _green : _border),
        ),
        child: Icon(
          icon,
          size: 16,
          color: filled ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  // ── Kupon ─────────────────────────────────────────────────────────────────
  Widget _buildKuponSection(BuildContext context) {
    return GestureDetector(
      onTap: () => _showVoucherSheet(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _appliedVoucher != null ? _green : _border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 18,
              color: _appliedVoucher != null ? _green : Colors.grey[400],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _appliedVoucher != null
                        ? 'Kupon: $_appliedVoucher'
                        : 'Pakai Kupon MaterialKu',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _appliedVoucher != null ? _green : Colors.black87,
                    ),
                  ),
                  Text(
                    'Hemat ongkir & diskon material bangunan',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Text(
              'Pilih',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _appliedVoucher != null ? _green : _green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVoucherSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Container(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pilih Voucher',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...MockData.vouchers.map(
              (v) => GestureDetector(
                onTap: () {
                  setState(() => _appliedVoucher = v.code);
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _green.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _green.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          v.code,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              v.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              v.description,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: _green,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Ringkasan Belanja ──────────────────────────────────────────────────────
  Widget _buildRingkasan(AppProvider provider) {
    final subtotal = provider.cartSubtotal;
    final totalQty = provider.cartItems
        .where((i) => i.isSelected)
        .fold(0, (sum, i) => sum + i.quantity);
    const shipping = 45000.0;
    const diskonMaterial = 15000.0;
    final total = subtotal - diskonMaterial + shipping;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Belanja',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          _ringkasanRow('Subtotal ($totalQty Barang)', _fmt(subtotal), null),
          const SizedBox(height: 8),
          _ringkasanRow('Diskon Material', '-${_fmt(diskonMaterial)}', _red),
          const SizedBox(height: 8),
          _ringkasanRow('Estimasi Ongkir (Kurir Toko)', _fmt(shipping), null),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFF3F4F6)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tagihan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              Text(
                _fmt(total),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: _green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ringkasanRow(String label, String value, Color? valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  // ── Bottom checkout bar ────────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context, AppProvider provider) {
    final subtotal = provider.cartSubtotal;
    const diskonMaterial = 15000.0;
    const shipping = 45000.0;
    final total = subtotal - diskonMaterial + shipping;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        14,
        16,
        MediaQuery.of(context).padding.bottom + 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Harga kiri
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Pembayaran',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
              Text(
                _fmt(total),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: _green,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          // Tombol lanjutkan
          Expanded(
            child: GestureDetector(
              onTap: () {
                final selected = provider.cartItems
                    .where((i) => i.isSelected)
                    .toList();
                if (selected.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pilih setidaknya 1 item'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                  return;
                }
                Navigator.pushNamed(context, '/checkout');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Lanjutkan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛒', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 16),
          const Text(
            'Keranjang Kosong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yuk, tambahkan produk ke keranjang\ndan mulai belanja',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 200,
            child: MKButton(
              label: 'Mulai Belanja',
              onPressed: () => Navigator.pushNamed(context, '/products'),
            ),
          ),
        ],
      ),
    );
  }
}
