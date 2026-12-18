import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/mk_button.dart';
import '../../providers/app_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  int _selectedShipping = 0;
  int _selectedPayment = 0;
  bool _isPlacingOrder = false;

  static const _shippingOptions = [
    'Pickup Toko',
    'Kurir Toko',
    'Delivery Reguler',
    'Express',
    'Truck',
  ];
  static const _shippingIcons = ['🏪', '🛵', '📦', '⚡', '🚚'];
  static const _shippingCosts = [0.0, 25000.0, 35000.0, 65000.0, 150000.0];
  static const _shippingEta = [
    'Ambil Sendiri',
    '1–2 jam',
    '1 hari',
    '4–6 jam',
    '2–3 hari',
  ];

  static const _paymentOptions = [
    'Transfer Bank',
    'Virtual Account',
    'QRIS',
    'E-Wallet',
    'COD',
  ];
  static const _paymentIcons = ['🏦', '💳', '📱', '💰', '💵'];

  double get _shippingCost => _shippingCosts[_selectedShipping];
  bool get _isFreeShipping => _shippingCost == 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final selectedItems = provider.cartItems
        .where((i) => i.isSelected)
        .toList();
    final subtotal = selectedItems.fold<double>(
      0,
      (sum, i) => sum + i.subtotal,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Checkout', style: AppTextStyles.h4),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: KeyedSubtree(
                  key: ValueKey(_currentStep),
                  child: [
                    _buildAddressStep(provider),
                    _buildProductStep(selectedItems),
                    _buildShippingStep(),
                    _buildPaymentStep(),
                    _buildConfirmStep(subtotal, provider),
                  ][_currentStep],
                ),
              ),
            ),
          ),
          _buildBottomCTA(subtotal, provider),
        ],
      ),
    );
  }

  // ── Step Indicator ──────────────────────────────────────────────────────────

  Widget _buildStepIndicator() {
    const steps = ['Alamat', 'Produk', 'Kirim', 'Bayar', 'Konfirmasi'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final i = e.key;
          final active = i == _currentStep;
          final done = i < _currentStep;
          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.success
                            : active
                            ? AppColors.primary
                            : const Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: done
                            ? const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? Colors.white
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      e.value,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active
                            ? AppColors.primary
                            : done
                            ? AppColors.success
                            : const Color(0xFFCBD5E1),
                      ),
                    ),
                  ],
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 14),
                      color: done ? AppColors.success : const Color(0xFFF1F5F9),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Step 1: Alamat ──────────────────────────────────────────────────────────

  Widget _buildAddressStep(AppProvider provider) {
    final name = provider.userName.isNotEmpty ? provider.userName : 'Pengguna';
    final phone = provider.userPhone.isNotEmpty ? provider.userPhone : '-';
    final address = provider.userAddress.isNotEmpty
        ? provider.userAddress
        : 'Alamat belum diatur';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alamat Pengiriman', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(name, style: AppTextStyles.labelLarge),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Utama',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                phone,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(address, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/addresses'),
          icon: const Icon(Icons.add_location_outlined, size: 16),
          label: const Text('Tambah / Ubah Alamat'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(double.infinity, 46),
          ),
        ),
      ],
    );
  }

  // ── Step 2: Produk ──────────────────────────────────────────────────────────

  Widget _buildProductStep(List items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 48,
              color: Color(0xFFCBD5E1),
            ),
            const SizedBox(height: 12),
            Text(
              'Tidak ada item dipilih',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Detail Produk (${items.length} item)', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final item = e.value;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: item.product.imageUrl.startsWith('assets/')
                              ? Image.asset(
                                  item.product.imageUrl,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 52,
                                    height: 52,
                                    color: const Color(0xFFF5F6FA),
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                )
                              : Image.network(
                                  item.product.imageUrl,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 52,
                                    height: 52,
                                    color: const Color(0xFFF5F6FA),
                                    child: const Icon(
                                      Icons.inventory_2_outlined,
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: AppTextStyles.labelMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.quantity} ${item.product.unit} × ${CurrencyFormatter.format(item.product.finalPrice)}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(item.subtotal),
                          style: AppTextStyles.labelMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── Step 3: Pengiriman ──────────────────────────────────────────────────────

  Widget _buildShippingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Metode Pengiriman', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        ...List.generate(_shippingOptions.length, (i) {
          final sel = _selectedShipping == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedShipping = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel ? AppColors.primarySurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: sel ? AppColors.primary : const Color(0xFFE2E8F0),
                  width: sel ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(_shippingIcons[i], style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _shippingOptions[i],
                          style: AppTextStyles.labelMedium,
                        ),
                        Text(
                          'Estimasi: ${_shippingEta[i]}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _shippingCosts[i] == 0
                        ? 'Gratis'
                        : CurrencyFormatter.format(_shippingCosts[i]),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: _shippingCosts[i] == 0
                          ? AppColors.success
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sel ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: sel
                        ? const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Step 4: Pembayaran ──────────────────────────────────────────────────────

  Widget _buildPaymentStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Metode Pembayaran', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        ...List.generate(_paymentOptions.length, (i) {
          final sel = _selectedPayment == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedPayment = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel ? AppColors.primarySurface : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: sel ? AppColors.primary : const Color(0xFFE2E8F0),
                  width: sel ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Text(_paymentIcons[i], style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _paymentOptions[i],
                      style: AppTextStyles.labelMedium,
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: sel ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: sel
                        ? const Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ── Step 5: Konfirmasi ──────────────────────────────────────────────────────

  Widget _buildConfirmStep(double subtotal, AppProvider provider) {
    final total = subtotal + _shippingCost + 2000;
    final name = provider.userName.isNotEmpty ? provider.userName : 'Pengguna';
    final address = provider.userAddress.isNotEmpty
        ? provider.userAddress
        : 'Alamat belum diatur';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Konfirmasi Pesanan', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        _confirmTile(
          Icons.location_on_outlined,
          'Alamat Pengiriman',
          '$name\n$address',
        ),
        const SizedBox(height: 10),
        _confirmTile(
          Icons.local_shipping_outlined,
          'Metode Pengiriman',
          '${_shippingOptions[_selectedShipping]} • ${_shippingEta[_selectedShipping]}',
        ),
        const SizedBox(height: 10),
        _confirmTile(
          Icons.payment_outlined,
          'Metode Pembayaran',
          _paymentOptions[_selectedPayment],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              _summaryRow('Subtotal', CurrencyFormatter.format(subtotal)),
              const SizedBox(height: 8),
              _summaryRow(
                'Ongkos Kirim',
                _isFreeShipping
                    ? 'Gratis'
                    : CurrencyFormatter.format(_shippingCost),
                valueColor: _isFreeShipping ? AppColors.success : null,
              ),
              const SizedBox(height: 8),
              _summaryRow('Biaya Layanan', CurrencyFormatter.format(2000)),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 8),
              _summaryRow(
                'Total Pembayaran',
                CurrencyFormatter.format(total),
                isBold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _confirmTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold ? AppTextStyles.labelLarge : AppTextStyles.bodySmall,
        ),
        Text(
          value,
          style: (isBold ? AppTextStyles.h4 : AppTextStyles.labelMedium)
              .copyWith(
                color:
                    valueColor ??
                    (isBold ? AppColors.primary : AppColors.textPrimary),
              ),
        ),
      ],
    );
  }

  // ── Bottom CTA ──────────────────────────────────────────────────────────────

  Widget _buildBottomCTA(double subtotal, AppProvider provider) {
    final isLast = _currentStep == 4;
    final total = subtotal + _shippingCost + 2000;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0) ...[
            OutlinedButton(
              onPressed: () => setState(() => _currentStep--),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(76, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: const BorderSide(color: AppColors.border),
              ),
              child: Text(
                'Kembali',
                style: AppTextStyles.buttonMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: MKButton(
              label: isLast
                  ? 'Buat Pesanan • ${CurrencyFormatter.format(total)}'
                  : 'Lanjutkan',
              isLoading: _isPlacingOrder,
              onPressed: () async {
                if (isLast) {
                  setState(() => _isPlacingOrder = true);
                  await Future.delayed(const Duration(milliseconds: 800));
                  if (!mounted) return;
                  // Simpan data cart sebelum di-clear
                  final cartItems = provider.cartItems
                      .where((i) => i.isSelected)
                      .toList();
                  final cartSnapshot = cartItems
                      .map(
                        (i) => {
                          'name': i.product.name,
                          'qty': i.quantity,
                          'unit': i.product.unit,
                          'weight': i.product.weight,
                          'price': i.product.finalPrice,
                          'subtotal': i.subtotal,
                          'imageUrl': i.product.imageUrl,
                        },
                      )
                      .toList();
                  final addressText = provider.userAddress.isNotEmpty
                      ? provider.userAddress
                      : 'Jl. Merdeka No. 45, Malang';
                  final sharedOrder = await provider.placeSharedOrder(
                    items: cartItems,
                    subtotal: subtotal,
                    shippingCost: _shippingCost,
                    total: total,
                    paymentMethod: _paymentOptions[_selectedPayment],
                    shippingMethod: _shippingOptions[_selectedShipping],
                    address: addressText,
                  );
                  if (!mounted) return;
                  provider.clearCart();
                  Navigator.pushReplacementNamed(
                    context,
                    '/waiting-payment',
                    arguments: {
                      'orderNumber': sharedOrder.orderNumber,
                      'payment': _paymentOptions[_selectedPayment],
                      'shipping':
                          '${_shippingOptions[_selectedShipping]} • ${_shippingEta[_selectedShipping]}',
                      'shippingName': _shippingOptions[_selectedShipping],
                      'address': addressText,
                      'total': total,
                      'subtotal': subtotal,
                      'shippingCost': _shippingCost,
                      'cartItems': cartSnapshot,
                      'userName': provider.userName,
                      'userPhone': provider.userPhone,
                    },
                  );
                } else {
                  setState(() => _currentStep++);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
