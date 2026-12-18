import 'dart:async';
import 'package:flutter/material.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});
  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;
  late Timer _etaTimer;
  int _etaMinutes = 18;

  static const _green = Color(0xFF16A34A);
  static const _greenL = Color(0xFFECFDF5);
  static const _bg = Color(0xFFF3F4F6);
  static const _border = Color(0xFFE5E7EB);
  static const _amber = Color(0xFFD97706);
  static const _amberL = Color(0xFFFFFBEB);
  static const _blue = Color(0xFF2563EB);
  static const _blueL = Color(0xFFEFF6FF);
  static const _red = Color(0xFFDC2626);

  // Timeline steps
  final _steps = [
    _Step(
      true,
      'Pembayaran Terverifikasi',
      '07:15 WIB',
      'Penerimaan armada pengiriman prioritas gudang.',
    ),
    _Step(
      true,
      'Pemuatan Selesai & Lolos QC',
      '07:30 WIB',
      '50 Sak Semen Tiga Roda dimuat rapi, tertutupi terpal '
          'ganda anti-hujan.',
    ),
    _Step(
      false,
      'Menuju Lokasi Proyek',
      '09:24 WIB',
      'Truk melintas Tol Becakayu, menuju Jl. Laut Band F3 '
          'No. 12, Duren Sawit.',
      isActive: true,
    ),
    _Step(
      false,
      'Sampai di Proyek & Serah Terima',
      '09:45 WIB',
      'Keperluan serta ada saat armada tiba & harus mundur di '
          'garasi.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _etaTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_etaMinutes > 0) setState(() => _etaMinutes--);
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _etaTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> data = args is Map<String, dynamic> ? args : {};
    final invoiceNo = data['invoice'] as String? ?? 'SJ/MTR/20241028/8811';
    final cartItems = (data['cartItems'] as List?) ?? [];
    final userName = data['userName'] as String? ?? 'Penerima';
    final userAddress =
        data['userAddress'] as String? ??
        'Jl. Laut Banda Blok F3 No. 12, Duren Sawit';

    return Scaffold(
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context, invoiceNo),
      body: Stack(
        children: [
          // ── Peta simulasi (full layar) ──────────────────────────────────
          _buildMapSimulation(),

          // ── Konten scrollable di bawah peta ────────────────────────────
          DraggableScrollableSheet(
            initialChildSize: 0.55,
            minChildSize: 0.55,
            maxChildSize: 0.95,
            builder: (_, scrollCtrl) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                controller: scrollCtrl,
                child: Column(
                  children: [
                    // Handle bar
                    Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 4),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Status badge
                          _buildStatusBadge(),
                          const SizedBox(height: 14),

                          // Timeline
                          _buildTimeline(),
                          const SizedBox(height: 16),

                          // Armada & Kru
                          _buildArmadaCard(),
                          const SizedBox(height: 12),

                          // Rincian muatan
                          _buildMuatanCard(cartItems),
                          const SizedBox(height: 12),

                          // Garansi sak
                          _buildGaransiCard(),
                          const SizedBox(height: 12),

                          // Catatan mandor
                          _buildCatatanMandorCard(userAddress),
                          const SizedBox(height: 12),

                          // Validasi serah terima
                          _buildValidasiCard(userName),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Bottom bar ────────────────────────────────────────────────────
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext ctx, String invoice) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 6,
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(ctx),
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Lacak Pengiriman',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              invoice,
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
      centerTitle: true,
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.share_outlined,
              size: 18,
              color: Colors.black87,
            ),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  // ── Peta simulasi ──────────────────────────────────────────────────────────
  Widget _buildMapSimulation() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      width: double.infinity,
      child: Stack(
        children: [
          // Background peta
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFD4E8C2),
                  Color(0xFFB8D4A8),
                  Color(0xFF9EC490),
                  Color(0xFFD4E8C2),
                ],
              ),
            ),
            child: CustomPaint(
              painter: _MapPainter(),
              child: const SizedBox.expand(),
            ),
          ),

          // Truk bergerak (animasi pulse)
          Positioned(
            top: MediaQuery.of(context).size.height * 0.18,
            left: MediaQuery.of(context).size.width * 0.38,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Transform.scale(
                scale: _pulseAnim.value,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: _green.withValues(alpha: 0.5),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_shipping_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),

          // Label Proyek Duren
          Positioned(
            top: 60,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _red,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.location_pin, color: Colors.white, size: 12),
                  SizedBox(width: 3),
                  Text(
                    'Proyek Duren',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ETA card
          Positioned(
            top: 100,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: _green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Estimasi Tiba:',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  Text(
                    '09:45 WIB (${_etaMinutes}m lagi)',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: _green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Kontrol peta
          Positioned(
            right: 12,
            top: MediaQuery.of(context).size.height * 0.18,
            child: Column(
              children: [
                _mapBtn(Icons.add_rounded),
                const SizedBox(height: 6),
                _mapBtn(Icons.remove_rounded),
                const SizedBox(height: 6),
                _mapBtn(Icons.my_location_rounded),
                const SizedBox(height: 6),
                _mapBtn(Icons.layers_outlined),
              ],
            ),
          ),

          // Label Hub Kalimalang
          Positioned(
            bottom: 60,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _border),
              ),
              child: Text(
                'Hub Kalimalang',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapBtn(IconData icon) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4),
        ],
      ),
      child: Icon(icon, size: 16, color: Colors.black87),
    );
  }

  // ── Status badge ───────────────────────────────────────────────────────────
  Widget _buildStatusBadge() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _greenL,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _green.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, __) => Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _green.withValues(alpha: _pulseAnim.value * 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Truk Dalam Perjalanan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          'No. SJ: MTR-8811',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.copy_outlined, size: 12, color: Color(0xFF9CA3AF)),
      ],
    );
  }

  // ── Timeline ───────────────────────────────────────────────────────────────
  Widget _buildTimeline() {
    return Column(
      children: _steps.asMap().entries.map((e) {
        final i = e.key;
        final s = e.value;
        final isLast = i == _steps.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: s.done
                        ? _green
                        : (s.isActive ? _amber : const Color(0xFFF3F4F6)),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: s.done ? _green : (s.isActive ? _amber : _border),
                      width: 2,
                    ),
                  ),
                  child: s.done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : s.isActive
                      ? const Icon(
                          Icons.local_shipping_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : const SizedBox.shrink(),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 40,
                    color: s.done
                        ? _green.withValues(alpha: 0.3)
                        : const Color(0xFFF3F4F6),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
                padding: s.isActive
                    ? const EdgeInsets.all(10)
                    : EdgeInsets.zero,
                decoration: s.isActive
                    ? BoxDecoration(
                        color: _amberL,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _amber.withValues(alpha: 0.3),
                        ),
                      )
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.title,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: s.done || s.isActive
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: s.done
                                  ? Colors.black87
                                  : (s.isActive
                                        ? const Color(0xFF92400E)
                                        : Colors.grey[500]),
                            ),
                          ),
                        ),
                        Text(
                          s.time,
                          style: TextStyle(
                            fontSize: 10,
                            color: s.isActive ? _amber : Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.desc,
                      style: TextStyle(
                        fontSize: 11,
                        color: s.isActive
                            ? const Color(0xFF92400E)
                            : Colors.grey[500],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  // ── Armada & Kru ───────────────────────────────────────────────────────────
  Widget _buildArmadaCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Armada & Kru Logistik',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _blueL,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _blue.withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'Truk Engkel 4-Roda',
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
          Row(
            children: [
              // Foto supir
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                  border: Border.all(color: _border, width: 2),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 28,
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
                          'Pak Joko Widodo',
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
                      'Sopir Armada MATERIALKU',
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: Color(0xFFFBBF24),
                        ),
                        const Text(
                          '4.9',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.directions_car_outlined,
                          size: 13,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'B 9421 KTY',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Kru bongkar
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _greenL,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _green.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.people_outline_rounded,
                  size: 14,
                  color: _green,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Tim Bongkar Toko (2 Kru)',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _green,
                    ),
                  ),
                ),
                Text(
                  'Kring Dari 3, Agus (Cap Dari)',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Gratis Langkir',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.phone_rounded,
                    size: 16,
                    color: Colors.black87,
                  ),
                  label: const Text(
                    'Hubungi Sopir',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/chat'),
                  icon: const Icon(
                    Icons.chat_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Chat WhatsApp',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Rincian muatan ─────────────────────────────────────────────────────────
  Widget _buildMuatanCard(List cartItems) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Rincian Muatan di Truk',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _blueL,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${cartItems.isNotEmpty ? cartItems.length : 1} '
                  'Produk (${cartItems.isNotEmpty ? cartItems.fold<int>(0, (s, i) => s + ((i as Map)['qty'] as int? ?? 0)) : 50} Sak)',
                  style: const TextStyle(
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
          const SizedBox(height: 8),

          if (cartItems.isEmpty)
            _muatanItem(
              'Semen Tiga Roda PCC 50 kg',
              'Jumlah: 50 Sak (2.5 Ton)',
              'Batch Pabrik 2024 • Standar SNI',
              'assets/images/icon_Semen.png',
            )
          else
            ...cartItems.map<Widget>((item) {
              final m = item as Map;
              final name = m['name'] as String? ?? '-';
              final qty = m['qty'] as int? ?? 1;
              final unit = m['unit'] as String? ?? 'pcs';
              final w = (m['weight'] as double?) ?? 0.0;
              final img = m['imageUrl'] as String? ?? '';
              return _muatanItem(
                name,
                'Jumlah: $qty $unit${w > 0 ? ' (${(qty * w / 1000).toStringAsFixed(1)} Ton)' : ''}',
                'Batch Pabrik 2024 • Standar SNI',
                img,
              );
            }),
        ],
      ),
    );
  }

  Widget _muatanItem(String name, String sub, String badge, String img) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: img.startsWith('assets/')
                ? Image.asset(
                    img,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _imgPlaceholder(),
                  )
                : (img.isNotEmpty
                      ? Image.network(
                          img,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imgPlaceholder(),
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
                  sub,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _greenL,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _green.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: _green,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Garansi sak ────────────────────────────────────────────────────────────
  Widget _buildGaransiCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _greenL,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _green.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_outlined, size: 16, color: _green),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Garansi Sak Utuh & Kering 100%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Bila ada sak robek atau basah terkena hujan saat '
                  'transit, digantikan secara otomatis dari armada.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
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

  // ── Catatan mandor ─────────────────────────────────────────────────────────
  Widget _buildCatatanMandorCard(String address) {
    return _card(
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded, color: _amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Catatan Mandor Proyek',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '"Portal penerimaan buka jam 06.00 – 21:00 WIB. '
                  'Truk engkel muat masuk sampai garasi/semen. '
                  'Mandor lapangan (Pak Dani) stand by di lokasi."',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    height: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: _green,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        address,
                        style: const TextStyle(
                          fontSize: 11,
                          color: _green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  // ── Validasi serah terima ──────────────────────────────────────────────────
  Widget _buildValidasiCard(String userName) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _greenL,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.qr_code_rounded,
                  color: _green,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Validasi Serah Terima',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              // QR code simulasi
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _border),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  size: 32,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Konfirmasi Pak semen di lokasi penerimaan.',
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 14),

          // PIN konfirmasi
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PIN KONFIRMASI PENERIMA',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[500],
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['4', '9', '2', '1']
                      .map(
                        (d) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          width: 48,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _green, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: _green.withValues(alpha: 0.15),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              d,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    'Berikan PIN ke Pak Joko setelah ${'50'} Sak '
                    'beres di lokasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Lihat Surat Jalan Digital
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _greenL,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _green.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.description_outlined, size: 16, color: _green),
                  SizedBox(width: 6),
                  Text(
                    'Lihat Surat Jalan Digital (e-DO)',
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
        ],
      ),
    );
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────────
  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.of(context).padding.bottom + 10,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Konfirmasi muatan diterima! '
                      'Masukkan PIN untuk menyelesaikan.',
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Color(0xFF16A34A),
                  ),
                );
              },
              icon: const Icon(
                Icons.check_circle_outline_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: const Text(
                'Konfirmasi Muatan Diterima',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tombol aktif otomatis saat armada tiba di lokasi (via GPS).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: child,
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        color: Color(0xFFCBD5E1),
        size: 20,
      ),
    );
  }
}

// ── Data model ────────────────────────────────────────────────────────────────
class _Step {
  final bool done;
  final String title, time, desc;
  final bool isActive;
  const _Step(
    this.done,
    this.title,
    this.time,
    this.desc, {
    this.isActive = false,
  });
}

// ── Custom painter untuk peta simulasi ────────────────────────────────────────
class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final highlightPaint = Paint()
      ..color = const Color(0xFF16A34A).withOpacity(0.6)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final tollPaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity(0.5)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Jalan-jalan horizontal
    for (
      double y = size.height * 0.15;
      y < size.height;
      y += size.height * 0.12
    ) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
    }

    // Jalan vertikal
    for (double x = size.width * 0.15; x < size.width; x += size.width * 0.18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    // Rute tol (diagonal biru)
    final tollPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.15,
        size.width * 0.9,
        size.height * 0.25,
      );
    canvas.drawPath(tollPath, tollPaint);

    // Rute armada (hijau highlight)
    final routePath = Path()
      ..moveTo(size.width * 0.15, size.height * 0.6)
      ..quadraticBezierTo(
        size.width * 0.3,
        size.height * 0.4,
        size.width * 0.42,
        size.height * 0.3,
      )
      ..quadraticBezierTo(
        size.width * 0.55,
        size.height * 0.2,
        size.width * 0.75,
        size.height * 0.15,
      );
    canvas.drawPath(routePath, highlightPaint);

    // Blok bangunan
    final buildPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final rects = [
      Rect.fromLTWH(
        size.width * 0.05,
        size.height * 0.2,
        size.width * 0.1,
        size.height * 0.08,
      ),
      Rect.fromLTWH(
        size.width * 0.25,
        size.height * 0.35,
        size.width * 0.12,
        size.height * 0.1,
      ),
      Rect.fromLTWH(
        size.width * 0.55,
        size.height * 0.3,
        size.width * 0.08,
        size.height * 0.07,
      ),
      Rect.fromLTWH(
        size.width * 0.7,
        size.height * 0.5,
        size.width * 0.15,
        size.height * 0.12,
      ),
      Rect.fromLTWH(
        size.width * 0.1,
        size.height * 0.55,
        size.width * 0.2,
        size.height * 0.15,
      ),
    ];
    for (final r in rects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(3)),
        buildPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
