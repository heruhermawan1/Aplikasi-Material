import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<_PayMethod> _methods = [
    _PayMethod('BCA', '****  ****  ****  1234', 'Transfer Bank',
        Icons.account_balance_outlined, const Color(0xFF005BAC),
        isDefault: true),
    _PayMethod('BRI', '****  ****  ****  5678', 'Transfer Bank',
        Icons.account_balance_outlined, const Color(0xFF006CB4)),
    _PayMethod('GoPay', '0812-3456-789', 'E-Wallet',
        Icons.account_balance_wallet_outlined, const Color(0xFF00AED6)),
    _PayMethod('OVO', '0812-3456-789', 'E-Wallet',
        Icons.account_balance_wallet_outlined, const Color(0xFF4C3494)),
  ];

  void _showAddSheet() {
    String selectedType = 'Transfer Bank';
    final nameCtrl = TextEditingController();
    final numberCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Tambah Metode Bayar',
                        style: AppTextStyles.h4),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Type selector
                Text('Tipe', style: AppTextStyles.labelMedium),
                const SizedBox(height: 8),
                Row(
                  children: ['Transfer Bank', 'E-Wallet', 'VA'].map((t) {
                    final sel = selectedType == t;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setSheetState(() => selectedType = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primarySurface
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: sel
                                    ? AppColors.primary
                                    : Colors.transparent),
                          ),
                          child: Center(
                            child: Text(t,
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: sel
                                        ? AppColors.primary
                                        : AppColors.textSecondary)),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _field('Nama Bank / Provider', 'contoh: BCA, GoPay', nameCtrl),
                const SizedBox(height: 12),
                _field('Nomor Rekening / HP', '0xxx xxxx xxxx', numberCtrl,
                    type: TextInputType.number),
                const SizedBox(height: 20),
                MKButton(
                  label: 'Tambahkan',
                  onPressed: () {
                    if (nameCtrl.text.isEmpty || numberCtrl.text.isEmpty)
                      return;
                    setState(() {
                      _methods.add(_PayMethod(
                        nameCtrl.text,
                        numberCtrl.text,
                        selectedType,
                        selectedType == 'E-Wallet'
                            ? Icons.account_balance_wallet_outlined
                            : Icons.account_balance_outlined,
                        AppColors.primary,
                      ));
                    });
                    Navigator.pop(ctx);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, String hint, TextEditingController ctrl,
      {TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: Color(0xFFADB5BD), fontSize: 14),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final banks = _methods.where((m) => m.type == 'Transfer Bank').toList();
    final ewallets = _methods.where((m) => m.type == 'E-Wallet').toList();
    final others = _methods
        .where((m) => m.type != 'Transfer Bank' && m.type != 'E-Wallet')
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Metode Pembayaran', style: AppTextStyles.h4),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add_rounded,
                size: 18, color: AppColors.primary),
            label: Text('Tambah',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (banks.isNotEmpty) ...[
            _sectionLabel('Transfer Bank'),
            const SizedBox(height: 10),
            ..._buildCards(banks),
            const SizedBox(height: 20),
          ],
          if (ewallets.isNotEmpty) ...[
            _sectionLabel('E-Wallet'),
            const SizedBox(height: 10),
            ..._buildCards(ewallets),
            const SizedBox(height: 20),
          ],
          if (others.isNotEmpty) ...[
            _sectionLabel('Lainnya'),
            const SizedBox(height: 10),
            ..._buildCards(others),
            const SizedBox(height: 20),
          ],
          // Security note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Data pembayaran kamu dienkripsi dan aman',
                    style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primary, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildCards(List<_PayMethod> methods) {
    return methods
        .map((m) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: m.isDefault
                    ? Border.all(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        width: 1.5)
                    : null,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: m.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(m.icon, color: m.color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(m.name,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B))),
                            if (m.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('Utama',
                                    style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(m.number,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF94A3B8))),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        color: Color(0xFFCBD5E1), size: 20),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    itemBuilder: (_) => [
                      if (!m.isDefault)
                        const PopupMenuItem(
                          value: 'default',
                          child: Text('Jadikan Utama'),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Hapus',
                            style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                    onSelected: (action) {
                      if (action == 'delete') {
                        setState(() => _methods.remove(m));
                      } else if (action == 'default') {
                        setState(() {
                          for (var x in _methods) x.isDefault = false;
                          m.isDefault = true;
                        });
                      }
                    },
                  ),
                ],
              ),
            ))
        .toList();
  }

  Widget _sectionLabel(String label) => Text(
        label.toUpperCase(),
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.8),
      );
}

class _PayMethod {
  final String name, number, type;
  final IconData icon;
  final Color color;
  bool isDefault;
  _PayMethod(this.name, this.number, this.type, this.icon, this.color,
      {this.isDefault = false});
}
