import 'package:flutter/material.dart';

class SuratJalanPreviewScreen extends StatefulWidget {
  final String nomorSJ;
  final String nomorBAST;
  final String tanggal;
  final String namaPenerima;
  final String alamatPenerima;
  final String teleponPenerima;
  final String namaSopir;
  final String kendaraan;
  final List<Map<String, String>> materials;
  final double totalHarga;

  const SuratJalanPreviewScreen({
    super.key,
    required this.nomorSJ,
    required this.nomorBAST,
    required this.tanggal,
    required this.namaPenerima,
    required this.alamatPenerima,
    required this.teleponPenerima,
    required this.namaSopir,
    required this.kendaraan,
    required this.materials,
    required this.totalHarga,
  });

  @override
  State<SuratJalanPreviewScreen> createState() =>
      _SuratJalanPreviewScreenState();
}

class _SuratJalanPreviewScreenState extends State<SuratJalanPreviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  static const _green = Color(0xFF16A34A);
  static const _greenD = Color(0xFF14532D);
  static const _greenL = Color(0xFFECFDF5);
  static const _border = Color(0xFFD1D5DB);
  static const _bg = Color(0xFFF3F4F6);
  static const _textHead = Color(0xFF111827);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Surat Jalan & BAST',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black54),
            tooltip: 'Bagikan',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Gunakan Print dari menu browser untuk menyimpan PDF',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: _green,
          unselectedLabelColor: Colors.grey[500],
          indicatorColor: _green,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Surat Jalan'),
            Tab(text: 'BAST'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_buildSuratJalan(), _buildBAST()],
      ),
    );
  }

  // ── Surat Jalan ────────────────────────────────────────────────────────────
  Widget _buildSuratJalan() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _docHeader('SURAT JALAN MATERIAL', 'DOKUMEN PENGIRIMAN BARANG'),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metaRow('Nomor', widget.nomorSJ),
                  const SizedBox(height: 14),

                  // Pengirim
                  _sectionTitle('INFORMASI PENGIRIM'),
                  _infoTable([
                    ['Nama Toko/Perusahaan', 'Toko Bangunan Tunas Harapan'],
                    ['Alamat', 'Jl. Kemang Raya No. 6, Kalimalang, Bekasi'],
                    ['No. Telepon', '0812-1010-1040'],
                  ]),
                  const SizedBox(height: 14),

                  // Penerima
                  _sectionTitle('INFORMASI PENERIMA'),
                  _infoTable([
                    ['Nama Penerima', widget.namaPenerima],
                    ['Perusahaan/Toko', '—'],
                    ['Alamat Pengiriman', widget.alamatPenerima],
                    ['No. Telepon', widget.teleponPenerima],
                  ]),
                  const SizedBox(height: 14),

                  // Pengiriman
                  _sectionTitle('INFORMASI PENGIRIMAN'),
                  _infoTable([
                    ['Tanggal Pengiriman', widget.tanggal],
                    ['Nama Kurir/Sopir', widget.namaSopir],
                    ['Kendaraan / No. Polisi', widget.kendaraan],
                  ]),
                  const SizedBox(height: 14),

                  // Daftar material
                  _sectionTitle('DAFTAR MATERIAL YANG DIKIRIM'),
                  _materialTable(widget.materials, withKeterangan: true),
                  const SizedBox(height: 10),

                  Text(
                    'Catatan Pengiriman: Transfer tepat sesuai tagihan. '
                    'Material telah diperiksa sebelum pengiriman.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // TTD
                  _signatureRow(),
                  const SizedBox(height: 14),

                  const Divider(),
                  Center(
                    child: Text(
                      'Surat jalan ini merupakan bukti pengiriman '
                      'material dan bukan bukti pembayaran.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── BAST ───────────────────────────────────────────────────────────────────
  Widget _buildBAST() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _docHeader('BERITA ACARA SERAH TERIMA (BAST)', 'MATERIAL BANGUNAN'),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _metaRow('Nomor', widget.nomorBAST),
                  const SizedBox(height: 10),
                  Text(
                    'Pada hari ini, ${widget.tanggal}, '
                    'telah dilakukan serah terima material antara:',
                    style: const TextStyle(fontSize: 12, height: 1.5),
                  ),
                  const SizedBox(height: 14),

                  // Pihak 1
                  _sectionTitle('PIHAK PERTAMA – PENYERAH'),
                  _infoTable([
                    ['Nama', 'Admin Toko Bangunan Tunas Harapan'],
                    ['Jabatan', 'Staf Pengiriman'],
                    ['Perusahaan', 'Toko Bangunan Tunas Harapan'],
                    ['Alamat', 'Jl. Kemang Raya No. 6, Kalimalang, Bekasi'],
                  ]),
                  const SizedBox(height: 14),

                  // Pihak 2
                  _sectionTitle('PIHAK KEDUA – PENERIMA'),
                  _infoTable([
                    ['Nama', widget.namaPenerima],
                    ['Jabatan', '—'],
                    ['Perusahaan/Instansi', '—'],
                    ['Alamat', widget.alamatPenerima],
                  ]),
                  const SizedBox(height: 14),

                  // Pasal 1
                  _sectionTitle('PASAL 1 – OBJEK SERAH TERIMA'),
                  Text(
                    'PIHAK PERTAMA menyerahkan dan PIHAK KEDUA menerima '
                    'material sebagai berikut:',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  _materialTable(widget.materials, withKeterangan: false),
                  const SizedBox(height: 14),

                  // Pasal 2
                  _sectionTitle('PASAL 2 – KONDISI MATERIAL'),
                  _checkItem('Baik dan lengkap.', checked: true),
                  _checkItem('Baik, tetapi terdapat kekurangan.'),
                  _checkItem('Terdapat kerusakan.'),
                  _checkItem('Perlu pemeriksaan lebih lanjut.'),
                  const SizedBox(height: 6),
                  Text(
                    'Keterangan/temuan: —',
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 14),

                  // Pasal 3
                  _sectionTitle('PASAL 3 – PERNYATAAN SERAH TERIMA'),
                  Text(
                    'Dengan ditandatanganinya berita acara ini, '
                    'PIHAK KEDUA menyatakan telah menerima material '
                    'sebagaimana tercantum dalam dokumen ini. '
                    'Kekurangan atau kerusakan yang ditemukan dicatat '
                    'pada bagian keterangan untuk menjadi dasar '
                    'tindak lanjut kedua belah pihak.',
                    style: const TextStyle(fontSize: 11, height: 1.5),
                  ),
                  const SizedBox(height: 20),

                  _signatureRow(),
                  const SizedBox(height: 14),

                  const Divider(),
                  Center(
                    child: Text(
                      'Toko Bangunan Tunas Harapan  |  '
                      'Dokumen Administrasi Pengiriman dan Serah Terima Material',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _docHeader(String title, String sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: const BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        children: [
          Text(
            'Toko Bangunan Tunas Harapan',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            sub,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        Text(value, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _greenL,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _green.withValues(alpha: 0.3)),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: _greenD,
        ),
      ),
    );
  }

  Widget _infoTable(List<List<String>> rows) {
    return Table(
      border: TableBorder.all(color: _border, width: 0.5),
      columnWidths: const {0: FixedColumnWidth(130), 1: FlexColumnWidth()},
      children: rows
          .map(
            (r) => TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(
                    r[0],
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _textHead,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(7),
                  child: Text(r[1], style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  Widget _materialTable(
    List<Map<String, String>> mats, {
    required bool withKeterangan,
  }) {
    final cols = withKeterangan
        ? [
            'No.',
            'Nama/Jenis Material',
            'Jumlah',
            'Satuan',
            'Kondisi',
            'Keterangan',
          ]
        : ['No.', 'Nama/Jenis Material', 'Jumlah', 'Satuan', 'Keterangan'];

    final widths = withKeterangan
        ? <int, TableColumnWidth>{
            0: const FixedColumnWidth(28),
            1: const FlexColumnWidth(3),
            2: const FixedColumnWidth(48),
            3: const FixedColumnWidth(48),
            4: const FixedColumnWidth(52),
            5: const FlexColumnWidth(2),
          }
        : <int, TableColumnWidth>{
            0: const FixedColumnWidth(28),
            1: const FlexColumnWidth(3),
            2: const FixedColumnWidth(48),
            3: const FixedColumnWidth(48),
            4: const FlexColumnWidth(2),
          };

    return Table(
      border: TableBorder.all(color: _border, width: 0.5),
      columnWidths: widths,
      children: [
        // Header
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFF374151)),
          children: cols
              .map(
                (c) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 5,
                  ),
                  child: Text(
                    c,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        // Data
        ...mats.asMap().entries.map((e) {
          final m = e.value;
          final cells = withKeterangan
              ? [
                  '${e.key + 1}',
                  m['nama'] ?? '',
                  m['jumlah'] ?? '',
                  m['satuan'] ?? '',
                  m['kondisi'] ?? 'Baik',
                  m['keterangan'] ?? '',
                ]
              : [
                  '${e.key + 1}',
                  m['nama'] ?? '',
                  m['jumlah'] ?? '',
                  m['satuan'] ?? '',
                  m['keterangan'] ?? '',
                ];
          return TableRow(
            children: cells
                .map(
                  (c) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    child: Text(c, style: const TextStyle(fontSize: 10)),
                  ),
                )
                .toList(),
          );
        }),
        // Empty rows
        ...List.generate(
          ((withKeterangan ? 6 : 5) - mats.length).clamp(0, 6),
          (_) => TableRow(
            children: List.generate(
              withKeterangan ? 6 : 5,
              (_) => const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                child: Text('', style: TextStyle(fontSize: 10)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _checkItem(String label, {bool checked = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(
            checked ? '☑' : '☐',
            style: TextStyle(
              fontSize: 14,
              color: checked ? _green : Colors.grey[600],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: checked ? FontWeight.w700 : FontWeight.w400,
              color: checked ? _textHead : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _signatureRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _signatureBox('PENGIRIM', 'Yang menyerahkan'),
        _signatureBox('PENERIMA', 'Yang menerima'),
      ],
    );
  }

  Widget _signatureBox(String title, String sub) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        Text(sub, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
        const SizedBox(height: 48),
        Container(width: 130, height: 1, color: Colors.black87),
        const SizedBox(height: 4),
        Text(
          '(                              )',
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
