import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/mock_data.dart';
import 'package:intl/intl.dart';

class PromoScreen extends StatefulWidget {
  const PromoScreen({super.key});

  @override
  State<PromoScreen> createState() => _PromoScreenState();
}

class _PromoScreenState extends State<PromoScreen> {
  int _selected = 0;
  final List<String> _categories = [
    'Semua',
    'Flash Sale',
    'Diskon',
    'Gratis Ongkir',
    'Cashback',
    'Bundle',
  ];

  @override
  Widget build(BuildContext context) {
    final allVouchers = MockData.vouchers;

    // Filter berdasarkan kategori yang dipilih
    final vouchers = _selected == 0
        ? allVouchers
        : allVouchers.where((v) {
            switch (_selected) {
              case 1: // Flash Sale — semua anggap promo terbatas
                return v.type == 'discount' && v.value >= 25;
              case 2: // Diskon
                return v.type == 'discount';
              case 3: // Gratis Ongkir
                return v.type == 'freeShipping';
              case 4: // Cashback
                return v.type == 'cashback';
              case 5: // Bundle — belum ada, tampilkan kosong
                return false;
              default:
                return true;
            }
          }).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Promo & Voucher'),
      ),
      body: Column(
        children: [
          // Category filter
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (_, index) {
                final isSelected = _selected == index;
                return GestureDetector(
                  onTap: () => setState(() => _selected = index),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _categories[index],
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Voucher list
          Expanded(
            child: vouchers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_offer_outlined,
                            size: 56, color: AppColors.border),
                        const SizedBox(height: 16),
                        Text('Tidak ada promo di kategori ini',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: vouchers.length,
                    separatorBuilder: (_, a) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final v = vouchers[index];
                      return _voucherCard(context, v);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _voucherCard(BuildContext context, voucher) {
    final Color color = voucher.type == 'discount'
        ? AppColors.primary
        : voucher.type == 'freeShipping'
        ? AppColors.info
        : AppColors.secondary;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Left color stripe
          Container(
            width: 80,
            height: 110,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  voucher.type == 'discount'
                      ? '${voucher.value.toInt()}%'
                      : voucher.type == 'freeShipping'
                      ? 'FREE\nONGKIR'
                      : 'Rp${(voucher.value / 1000).toInt()}rb',
                  style: AppTextStyles.h3.copyWith(
                    color: Colors.white,
                    fontSize: voucher.type == 'freeShipping' ? 14 : 22,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'OFF',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          // Dotted separator
          SizedBox(
            height: 110,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 0),
                ...List.generate(
                  8,
                  (_) =>
                      Container(width: 4, height: 6, color: AppColors.border),
                ),
                const SizedBox(height: 0),
              ],
            ),
          ),
          // Right content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          voucher.title,
                          style: AppTextStyles.labelLarge,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: color.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          voucher.code,
                          style: AppTextStyles.caption.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(voucher.description, style: AppTextStyles.bodySmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_outlined,
                        size: 12,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Berlaku s/d ${DateFormat('dd MMM yyyy').format(voucher.expiredAt)}',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        minimumSize: const Size(0, 34),
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(
                        'Gunakan',
                        style: AppTextStyles.labelMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
