import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/admin_theme.dart';
import '../../models/order.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';
import 'order_detail_screen.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});
  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  String _search = '';

  static const _tabs = [
    'Semua',
    'Menunggu',
    'Diproses',
    'Dikirim',
    'Selesai',
    'Batal',
  ];

  String _fmt(double v) => fmtRp(v);

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    // DefaultTabController membungkus semuanya — tidak perlu vsync manual
    return DefaultTabController(
      length: _tabs.length,
      child: Column(
        children: [
          // ── Header + TabBar ───────────────────────────────────────────
          Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      const Text(
                        'Pesanan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${admin.transaksiCount} aktif · ${fmtRp(admin.omzetTotal)}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: _tabs.map((t) => Tab(text: t)).toList(),
                  labelColor: AdminTheme.primary,
                  unselectedLabelColor: AdminTheme.textSecondary,
                  indicatorColor: AdminTheme.primary,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // ── Search ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Cari nomor / nama pelanggan...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: AdminTheme.textSecondary,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AdminTheme.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // ── TabBarView ────────────────────────────────────────────────
          Expanded(
            child: TabBarView(
              children: _tabs.map((tab) {
                final list = admin.orders.where((o) {
                  final matchTab =
                      tab == 'Semua' ||
                      o.status == tab ||
                      (tab == 'Dikirim' &&
                          (o.status == 'Dikirim' ||
                              o.status == 'Dalam Rute' ||
                              o.status == 'Siap Muat'));
                  final matchSearch =
                      _search.isEmpty ||
                      o.no.toLowerCase().contains(_search.toLowerCase()) ||
                      o.customer.toLowerCase().contains(_search.toLowerCase());
                  return matchTab && matchSearch;
                }).toList();

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      'Tidak ada pesanan',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final o = list[i];
                    return _buildOrderCard(context, o);
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, AdminOrder o) {
    final sc = o.statusColor;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                o.no,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                o.timeLabel,
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: sc.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  o.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: sc,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            o.customer,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
          Text(
            o.items,
            style: const TextStyle(
              fontSize: 11,
              color: AdminTheme.textSecondary,
            ),
          ),
          Text(
            '${o.payment} · ${o.armada ?? "belum ada armada"}',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                _fmt(o.total),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderNo: o.no),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AdminTheme.primary),
                  minimumSize: const Size(80, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: const Text(
                  'Detail',
                  style: TextStyle(
                    fontSize: 12,
                    color: AdminTheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
