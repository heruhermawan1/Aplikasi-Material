import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/mk_button.dart';
import '../../core/widgets/mk_text_field.dart';

class ResellerScreen extends StatefulWidget {
  const ResellerScreen({super.key});

  @override
  State<ResellerScreen> createState() => _ResellerScreenState();
}

class _ResellerScreenState extends State<ResellerScreen> {
  bool _showForm = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _businessCtrl = TextEditingController();
  bool _isLoading = false;
  bool _registered = false;

  final _benefits = [
    _Benefit(Icons.percent_rounded, 'Diskon 5–15%',
        'Harga khusus reseller untuk semua produk', const Color(0xFF0D6B47)),
    _Benefit(Icons.local_shipping_outlined, 'Free Ongkir',
        'Gratis ongkir untuk pembelian min. Rp 1 juta', const Color(0xFF2563EB)),
    _Benefit(Icons.support_agent_outlined, 'CS Prioritas',
        'Layanan customer service jalur khusus', const Color(0xFF8B5CF6)),
    _Benefit(Icons.bar_chart_rounded, 'Dashboard Penjualan',
        'Pantau omzet dan komisi real-time', const Color(0xFFFF6B35)),
    _Benefit(Icons.card_giftcard_rounded, 'Bonus Komisi',
        'Komisi hingga 5% dari setiap transaksi', const Color(0xFFF59E0B)),
    _Benefit(Icons.workspace_premium_rounded, 'Badge Reseller',
        'Tampil profesional dengan badge terverifikasi', const Color(0xFF10B981)),
  ];

  final _tiers = [
    _Tier('Silver', 'Rp 0', 'Gratis', const Color(0xFFC0C0C0), [
      'Diskon 5%',
      'Free ongkir min. Rp 2 jt',
      'Komisi 2%',
    ]),
    _Tier('Gold', 'Rp 5.000.000', 'Min. omzet/bulan', const Color(0xFFFFD700),
        [
          'Diskon 10%',
          'Free ongkir min. Rp 1 jt',
          'Komisi 3.5%',
          'CS prioritas',
        ]),
    _Tier('Platinum', 'Rp 15.000.000', 'Min. omzet/bulan',
        const Color(0xFF0D6B47), [
      'Diskon 15%',
      'Free ongkir semua order',
      'Komisi 5%',
      'CS 24 jam',
      'Bonus bulanan',
    ]),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _businessCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameCtrl.text.isEmpty || _phoneCtrl.text.isEmpty) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() { _isLoading = false; _registered = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Program Reseller', style: AppTextStyles.h4),
        centerTitle: true,
      ),
      body: _registered ? _buildSuccess() : _buildContent(),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Hero
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D6B47), Color(0xFF1DB954)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('BERGABUNG SEKARANG',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Jadilah Reseller\nMaterialKu',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.25),
              ),
              const SizedBox(height: 8),
              Text(
                'Hasilkan pendapatan tambahan dengan menjual material bangunan berkualitas',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _heroStat('500+', 'Reseller Aktif'),
                  const SizedBox(width: 20),
                  _heroStat('Rp 5jt+', 'Rata-rata/bulan'),
                  const SizedBox(width: 20),
                  _heroStat('15%', 'Diskon Max'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        Text('Keuntungan Reseller', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: _benefits
              .map((b) => Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8)
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: b.color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(b.icon, size: 17, color: b.color),
                        ),
                        const Spacer(),
                        Text(b.title,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B))),
                        const SizedBox(height: 2),
                        Text(b.subtitle,
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF94A3B8)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ))
              .toList(),
        ),

        const SizedBox(height: 24),
        Text('Level Reseller', style: AppTextStyles.h4),
        const SizedBox(height: 14),
        ..._tiers.map((t) => _tierCard(t)),

        const SizedBox(height: 24),
        if (!_showForm)
          MKButton(
            label: 'Daftar Jadi Reseller',
            onPressed: () => setState(() => _showForm = true),
          )
        else ...[
          Text('Formulir Pendaftaran', style: AppTextStyles.h4),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Column(
              children: [
                MKTextField(
                  label: 'Nama Lengkap *',
                  hint: 'Nama sesuai KTP',
                  controller: _nameCtrl,
                  prefixIcon: const Icon(Icons.person_outline,
                      size: 20, color: AppColors.textHint),
                ),
                const SizedBox(height: 14),
                MKTextField(
                  label: 'Nomor HP *',
                  hint: '08xx-xxxx-xxxx',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined,
                      size: 20, color: AppColors.textHint),
                ),
                const SizedBox(height: 14),
                MKTextField(
                  label: 'Nama Usaha / Toko',
                  hint: 'Opsional',
                  controller: _businessCtrl,
                  prefixIcon: const Icon(Icons.store_outlined,
                      size: 20, color: AppColors.textHint),
                ),
                const SizedBox(height: 20),
                MKButton(
                    label: 'Kirim Pendaftaran',
                    onPressed: _register,
                    isLoading: _isLoading),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _tierCard(_Tier t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.color.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03), blurRadius: 8)
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(t.name[0],
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: t.color)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(t.name,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: t.color)),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(t.price,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B))),
                        Text(t.priceLabel,
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFF94A3B8))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...t.perks.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle_rounded,
                              size: 14, color: t.color),
                          const SizedBox(width: 6),
                          Text(p,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF475569))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75), fontSize: 11)),
      ],
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                  color: AppColors.successSurface, shape: BoxShape.circle),
              child: const Icon(Icons.workspace_premium_rounded,
                  size: 52, color: AppColors.success),
            ),
            const SizedBox(height: 24),
            Text('Pendaftaran Diterima!',
                style: AppTextStyles.h2, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Tim kami akan menghubungi ${_nameCtrl.text} dalam 1×24 jam untuk proses verifikasi.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary, height: 1.6),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 36),
            MKButton(
                label: 'Kembali ke Beranda',
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/home')),
          ],
        ),
      ),
    );
  }
}

class _Benefit {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  const _Benefit(this.icon, this.title, this.subtitle, this.color);
}

class _Tier {
  final String name, price, priceLabel;
  final Color color;
  final List<String> perks;
  const _Tier(this.name, this.price, this.priceLabel, this.color, this.perks);
}
