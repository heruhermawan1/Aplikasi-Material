import 'package:flutter/material.dart';

class PusatBantuanScreen extends StatefulWidget {
  const PusatBantuanScreen({super.key});

  @override
  State<PusatBantuanScreen> createState() => _PusatBantuanScreenState();
}

class _PusatBantuanScreenState extends State<PusatBantuanScreen> {
  final _searchCtrl = TextEditingController();
  int? _expandedFaq;

  static const _green = Color(0xFF1A7A3C);
  static const _greenLight = Color(0xFFE8F5EE);
  static const _bg = Color(0xFFF5F6FA);
  static const _border = Color(0xFFE5E7EB);

  static const _pintasTags = [
    'Lacak Armada',
    'Faktur Pajak PPN',
    'Retur & BAST',
  ];

  static const _kategoris = [
    _Kategori(
      Icons.receipt_long_outlined,
      'Pesanan &\nPembayaran',
      'Metode VA, Tempo/TOP...',
    ),
    _Kategori(
      Icons.local_shipping_outlined,
      'Pengiriman &\nArmada',
      'GPS ritase, bongkar muat',
    ),
    _Kategori(
      Icons.description_outlined,
      'Faktur Pajak\n& PPN',
      'e-Faktur 11%, NPWP...',
    ),
    _Kategori(
      Icons.inventory_2_outlined,
      'Mutu Semen\n& BAST',
      'SOP klaim zak robek/basah',
    ),
    _Kategori(
      Icons.calculate_outlined,
      'Estimasi &\nKalkulator',
      'Perhitungan volume...',
    ),
    _Kategori(
      Icons.person_outline_rounded,
      'Profil &\nAkun Mitra',
      'Mandor, subkontraktor, PIN',
    ),
  ];

  static const _faqs = [
    _Faq(
      'Berapa batas minimal pemesanan semen gratis ongkir?',
      'Pemesanan semen minimal 50 sak (2.500 kg) mendapatkan gratis ongkir untuk radius pengiriman hingga 15 km dari gudang depo terdekat. Untuk pesanan di bawah minimum, biaya ongkir dihitung berdasarkan jarak dan tonase.',
    ),
    _Faq(
      'Bagaimana prosedur klaim retur jika ada semen basah?',
      'Klaim retur semen basah/rusak dapat diajukan maksimal 24 jam setelah material diterima. Foto kondisi material, nomor invoice, dan data penerima wajib dilampirkan melalui fitur Klaim BAST di aplikasi atau hubungi CS.',
    ),
    _Faq(
      'Apakah PT/CV kontraktor bisa menerbitkan e-Faktur PPN 11%?',
      'Ya. Pelanggan dengan status Mitra Proyek Terverifikasi (NPWP aktif) dapat mengajukan penerbitan e-Faktur PPN 11% untuk setiap transaksi di atas Rp 1.000.000. Proses penerbitan maksimal 3 hari kerja.',
    ),
    _Faq(
      'Berapa estimasi kedatangan armada ritase dump truck?',
      'Estimasi kedatangan armada dump truck adalah 1–3 jam setelah konfirmasi order, tergantung ketersediaan armada dan jarak dari depo. Tracking real-time tersedia di menu Lacak Armada.',
    ),
    _Faq(
      'Bagaimana syarat pengajuan pembayaran Tempo (TOP)?',
      'Pembayaran Tempo (TOP) tersedia untuk mitra proyek dengan riwayat transaksi minimal 3 bulan, total pembelian kumulatif ≥ Rp 25 juta, dan telah melengkapi verifikasi data perusahaan (KTP direktur + SIUP/NIB).',
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top search bar ─────────────────────────────────────────────
            _buildTopSearchBar(),

            // ── Body ───────────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    // ── Header Pusat Bantuan ──────────────────────────────────
                    _buildHeader(context),

                    // ── Status sistem ─────────────────────────────────────────
                    _buildStatusSistem(),

                    const SizedBox(height: 20),

                    // ── Kategori Topik ────────────────────────────────────────
                    _buildKategoriTopik(),

                    const SizedBox(height: 16),

                    // ── Panduan SOP ───────────────────────────────────────────
                    _buildPanduanSOP(),

                    const SizedBox(height: 20),

                    // ── FAQ ───────────────────────────────────────────────────
                    _buildFAQ(),

                    const SizedBox(height: 20),

                    // ── Bantuan Langsung ──────────────────────────────────────
                    _buildBantuanLangsung(context),

                    const SizedBox(height: 16),

                    // ── Footer ────────────────────────────────────────────────
                    Text(
                      'MATERIALKU Care • PT Material Konstruksi Utama',
                      style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top search bar ─────────────────────────────────────────────────────────
  Widget _buildTopSearchBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          // Search input
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _border),
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() {}),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari kendala, invoice, nomor resi pengirim',
                      hintStyle: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[400],
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Colors.grey[400],
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _green,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Cari',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Pintas tags
          Row(
            children: [
              Text(
                'PINTAS:  ',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[500],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _pintasTags
                        .map(
                          (tag) => GestureDetector(
                            onTap: () => setState(() {
                              _searchCtrl.text = tag;
                            }),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: _border),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF374151),
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pusat Bantuan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              Text(
                'Bantuan Proyek & Pengadaan',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF374151),
              size: 22,
            ),
            onPressed: () {},
          ),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: _greenLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headset_mic_outlined,
              color: _green,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  // ── Status sistem ─────────────────────────────────────────────────────────
  Widget _buildStatusSistem() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: _green,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sistem Logistik & Gudang',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  'Semua ritase armada material proyek berjalan sesuai jadwal',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Normal',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _green,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'AKTIF',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Kategori Topik ─────────────────────────────────────────────────────────
  Widget _buildKategoriTopik() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Kategori Topik Bantuan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              const Spacer(),
              Text(
                'Pilih kategori',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _kategoris.length,
            itemBuilder: (_, i) {
              final k = _kategoris[i];
              return GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _greenLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(k.icon, size: 18, color: _green),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              k.title,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                              ),
                              maxLines: 2,
                            ),
                            Text(
                              k.subtitle,
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.grey[500],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Panduan SOP ────────────────────────────────────────────────────────────
  Widget _buildPanduanSOP() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _greenLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              color: _green,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'PANDUAN LAPANGAN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SOP-06',
                        style: TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'SOP Cek Fisik Material Sa',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                Text(
                  'Standar inspeksi kantong semen',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _greenLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _green.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'Buka SOP',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── FAQ ────────────────────────────────────────────────────────────────────
  Widget _buildFAQ() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Pertanyaan Populer',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Sering Ditanyakan',
                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _border),
            ),
            child: Column(
              children: _faqs.asMap().entries.map((e) {
                final i = e.key;
                final faq = e.value;
                final isExpanded = _expandedFaq == i;
                final isLast = i == _faqs.length - 1;
                return Column(
                  children: [
                    GestureDetector(
                      onTap: () =>
                          setState(() => _expandedFaq = isExpanded ? null : i),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                faq.question,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isExpanded
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: const Color(0xFF111827),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              isExpanded
                                  ? Icons.remove_rounded
                                  : Icons.add_rounded,
                              size: 18,
                              color: isExpanded ? _green : Colors.grey[500],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isExpanded)
                      Container(
                        width: double.infinity,
                        color: _greenLight,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Text(
                          faq.answer,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF374151),
                            height: 1.5,
                          ),
                        ),
                      ),
                    if (!isLast)
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bantuan Langsung ───────────────────────────────────────────────────────
  Widget _buildBantuanLangsung(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _greenLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'BANTUAN LANGSUNG',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: _green,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: _green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Respons Cepat',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Masih Butuh Bantuan Langsung?',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tim logistik & CS MATERIALKU siap mendampingi kebutuhan proyek Anda.',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          const SizedBox(height: 14),
          // Tombol
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/chat'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Chat CS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _border),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          color: Color(0xFF374151),
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'WhatsApp Tim',
                          style: TextStyle(
                            color: Color(0xFF374151),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'Waktu tunggu rata-rata • 2 menit • Aktif 07.00 – 21.00 WIB',
              style: TextStyle(fontSize: 10, color: Colors.grey[400]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data models ───────────────────────────────────────────────────────────────
class _Kategori {
  final IconData icon;
  final String title;
  final String subtitle;
  const _Kategori(this.icon, this.title, this.subtitle);
}

class _Faq {
  final String question;
  final String answer;
  const _Faq(this.question, this.answer);
}
