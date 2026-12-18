import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Membership'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Member card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFB8860B), Color(0xFFFFD700)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 28)),
                      const Spacer(),
                      Text(
                        'GOLD MEMBER',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Heru Santoso',
                    style: AppTextStyles.h2.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Member sejak: Jan 2025',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Poin Saya',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '1.250 Poin',
                            style: AppTextStyles.h3.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFB8860B),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: const Size(0, 36),
                        ),
                        child: Text(
                          'Tukar Poin',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: const Color(0xFFB8860B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Progress to next level
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Menuju Platinum', style: AppTextStyles.labelLarge),
                      const Spacer(),
                      Text(
                        '1.250 / 5.000 Poin',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearPercentIndicator(
                    lineHeight: 10,
                    percent: 0.25,
                    backgroundColor: AppColors.border,
                    progressColor: AppColors.gold,
                    barRadius: const Radius.circular(5),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Butuh 3.750 poin lagi untuk naik ke Platinum',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Level comparison
            Text('Level Membership', style: AppTextStyles.h4),
            const SizedBox(height: 12),
            _levelCard(
              'Bronze',
              '🥉',
              AppColors.bronze,
              '0 - 499 Poin',
              false,
              ['Diskon 5% untuk produk pilihan', 'Gratis ongkir 2x/bulan'],
            ),
            const SizedBox(height: 10),
            _levelCard(
              'Silver',
              '🥈',
              AppColors.silver,
              '500 - 1.999 Poin',
              false,
              [
                'Diskon 10% untuk semua produk',
                'Gratis ongkir 5x/bulan',
                'Akses Flash Sale lebih awal',
              ],
            ),
            const SizedBox(height: 10),
            _levelCard(
              'Gold',
              '⭐',
              AppColors.gold,
              '2.000 - 4.999 Poin',
              true,
              [
                'Diskon 15% untuk semua produk',
                'Gratis ongkir unlimited',
                'Harga reseller khusus',
                'CS prioritas',
              ],
            ),
            const SizedBox(height: 10),
            _levelCard(
              'Platinum',
              '💎',
              AppColors.platinum,
              '5.000+ Poin',
              false,
              [
                'Diskon 20% + cashback 5%',
                'Gratis ongkir unlimited',
                'Account manager dedicated',
                'Harga kontraktor',
                'Akses program grosir eksklusif',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _levelCard(
    String level,
    String icon,
    Color color,
    String range,
    bool isCurrent,
    List<String> benefits,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrent ? color.withValues(alpha: 0.1) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isCurrent
            ? Border.all(color: color, width: 2)
            : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Text(
                level,
                style: AppTextStyles.h4.copyWith(
                  color: isCurrent ? color : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Level Saya',
                    style: AppTextStyles.caption.copyWith(color: Colors.white),
                  ),
                ),
              const Spacer(),
              Text(range, style: AppTextStyles.caption.copyWith(color: color)),
            ],
          ),
          const SizedBox(height: 10),
          ...benefits.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: isCurrent ? color : AppColors.textHint,
                  ),
                  const SizedBox(width: 6),
                  Text(b, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

