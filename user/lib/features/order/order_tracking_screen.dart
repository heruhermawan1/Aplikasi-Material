import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../models/order_model.dart';
import '../../providers/app_provider.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final argOrder = (ModalRoute.of(context)?.settings.arguments as OrderModel?);
    final allOrders = context.watch<AppProvider>().orders;
    final order = argOrder == null
        ? null
        : allOrders.firstWhere(
            (o) => o.orderNumber == argOrder.orderNumber,
            orElse: () => argOrder,
          );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lacak Pesanan')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: Color(0xFFCBD5E1),
              ),
              SizedBox(height: 16),
              Text(
                'Tidak ada pesanan yang dipilih',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Lacak Pesanan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/invoice', arguments: order),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Order number + courier info
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('🚚', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.orderNumber,
                              style: AppTextStyles.h4.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Status: ${order.status}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          order.status,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (order.trackingNumber != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'No. Resi',
                                  style: AppTextStyles.caption.copyWith(
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  order.trackingNumber!,
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Estimasi Tiba',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                              Text(
                                order.estimatedDelivery != null
                                    ? DateFormat(
                                        'dd MMM, HH:mm',
                                      ).format(order.estimatedDelivery!)
                                    : '-',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Courier info
            if (order.courierName != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('🚴', style: TextStyle(fontSize: 22)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.courierName!,
                            style: AppTextStyles.labelLarge,
                          ),
                          Text(
                            'Kurir MaterialKu',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.phone_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.chat_outlined,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Timeline
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Riwayat Pengiriman', style: AppTextStyles.h4),
                  const SizedBox(height: 12),
                  ...order.trackingSteps.asMap().entries.map((entry) {
                    final index = entry.key;
                    final step = entry.value;
                    final isFirst = index == 0;
                    final isLast = index == order.trackingSteps.length - 1;

                    return TimelineTile(
                      isFirst: isFirst,
                      isLast: isLast,
                      beforeLineStyle: LineStyle(
                        color: step.isCompleted
                            ? AppColors.primary
                            : AppColors.border,
                        thickness: 2,
                      ),
                      afterLineStyle: LineStyle(
                        color:
                            (index < order.trackingSteps.length - 1 &&
                                order.trackingSteps[index + 1].isCompleted)
                            ? AppColors.primary
                            : AppColors.border,
                        thickness: 2,
                      ),
                      indicatorStyle: IndicatorStyle(
                        width: 20,
                        height: 20,
                        color: step.isCompleted
                            ? AppColors.primary
                            : step.isActive
                            ? AppColors.secondary
                            : AppColors.border,
                        indicator: Container(
                          decoration: BoxDecoration(
                            color: step.isCompleted
                                ? AppColors.primary
                                : step.isActive
                                ? AppColors.secondary
                                : AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: step.isCompleted
                                  ? AppColors.primary
                                  : step.isActive
                                  ? AppColors.secondary
                                  : AppColors.border,
                              width: 2,
                            ),
                          ),
                          child: step.isCompleted
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 11,
                                  color: Colors.white,
                                )
                              : step.isActive
                              ? const Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                      endChild: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 0, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: AppTextStyles.labelMedium.copyWith(
                                color: step.isActive
                                    ? AppColors.secondary
                                    : step.isCompleted
                                    ? AppColors.textPrimary
                                    : AppColors.textHint,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              step.description,
                              style: AppTextStyles.caption,
                            ),
                            if (step.time != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy, HH:mm',
                                ).format(step.time!),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          16,
          12,
          16,
          MediaQuery.of(context).padding.bottom + 12,
        ),
        color: AppColors.surface,
        child: Row(
          children: [
            Expanded(
              child: MKButton(
                label: 'Hubungi CS',
                type: MKButtonType.outline,
                prefixIcon: const Icon(
                  Icons.support_agent_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                onPressed: () => Navigator.pushNamed(context, '/chat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MKButton(
                label: 'Konfirmasi Terima',
                onPressed: () async {
                  await context
                      .read<AppProvider>()
                      .confirmOrderReceived(order.orderNumber);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Pesanan berhasil dikonfirmasi selesai. Terima kasih!',
                      ),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
