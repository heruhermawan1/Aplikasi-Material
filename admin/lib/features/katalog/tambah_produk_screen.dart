import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:matrial_shared/matrial_shared.dart';

import '../../core/services/firebase_options_admin.dart';
import '../../core/theme/admin_theme.dart';
import '../../core/utils/pick_image.dart';
import '../../models/product.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';

class TambahProdukScreen extends StatefulWidget {
  const TambahProdukScreen({super.key});

  @override
  State<TambahProdukScreen> createState() => _TambahProdukScreenState();
}

class _TambahProdukScreenState extends State<TambahProdukScreen> {
  // ── Controllers ──────────────────────────────────────────────────────────
  final _namaMaterialCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();
  final _hargaPokokCtrl = TextEditingController();
  final _hargaJualCtrl = TextEditingController();
  final _minPembelianCtrl = TextEditingController();
  final _hargaPartialCtrl = TextEditingController();
  final _stokAwalCtrl = TextEditingController();
  final _bufferCtrl = TextEditingController();
  final _bobotCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _promoPersenCtrl = TextEditingController(text: '10');
  final _promoPeriodeCtrl = TextEditingController(text: '1–31 Des');

  // ── State ──────────────────────────────────────────────────────────────
  String _selectedKategori = 'Semen & Mortar';
  String _selectedSatuan = 'Sak (Karung)';
  bool _hargaPartialOn = true;
  bool _kasirOn = true;
  bool _onlineMandorOn = true;
  bool _promoOn = false;
  String _selectedGudang = 'Gudang B - Blok G3 / Rak Semen';
  String _selectedSupplier = 'PT Solusi Bangun Indonesia Tok';
  final List<Uint8List> _fotoBytes = [];

  static const _orange = Color(0xFFE85D04);
  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _blue = Color(0xFF2563EB);
  static const _border = Color(0xFFE5E7EB);
  static const _bg = Color(0xFFF3F4F6);

  static const _kategoriList = [
    'Semen & Mortar',
    'Besi & Baja',
    'Pasir & Agregat',
    'Bata & Batako',
    'Cat & Kimia',
    'Pipa & Sanitasi',
  ];

  static const _satuanList = [
    'Sak (Karung)',
    'Batang',
    'M³ (Kubik)',
    'Pcs',
    'Pail (Kaleng)',
    'Dus (Box)',
    'Meter',
    'Kg',
  ];

  static const _satuanUnitMap = {
    'Sak (Karung)': 'sak',
    'Batang': 'btg',
    'M³ (Kubik)': 'm³',
    'Pcs': 'pcs',
    'Pail (Kaleng)': 'pail',
    'Dus (Box)': 'dus',
    'Meter': 'm',
    'Kg': 'kg',
  };

  static const _kategoriKatalogMap = {
    'Semen & Mortar': 'Semen',
    'Besi & Baja': 'Besi & Baja',
    'Pasir & Agregat': 'Pasir & Tanah',
    'Bata & Batako': 'Bata & Batako',
    'Cat & Kimia': 'Cat & Finishing',
    'Pipa & Sanitasi': 'Pipa & Sanitasi',
  };

  static const _gudangList = [
    'Gudang B - Blok G3 / Rak Semen',
    'Gudang A - Area Material Berat',
    'Depo Pasir Terbuka',
    'Gudang Besi Rak B',
    'Rak Cat C-01',
    'Gudang Pipa D-01',
  ];

  static const _supplierList = [
    'PT Solusi Bangun Indonesia Tok',
    'CV Maju Jaya Material',
    'PT Semen Gresik Distributor',
  ];

  @override
  void dispose() {
    _namaMaterialCtrl.dispose();
    _skuCtrl.dispose();
    _hargaPokokCtrl.dispose();
    _hargaJualCtrl.dispose();
    _minPembelianCtrl.dispose();
    _hargaPartialCtrl.dispose();
    _stokAwalCtrl.dispose();
    _bufferCtrl.dispose();
    _bobotCtrl.dispose();
    _deskripsiCtrl.dispose();
    _promoPersenCtrl.dispose();
    _promoPeriodeCtrl.dispose();
    super.dispose();
  }

  // ── Aksi ────────────────────────────────────────────────────────────────
  Product? _buildProduct() {
    final nama = _namaMaterialCtrl.text.trim();
    final sku = _skuCtrl.text.trim().toUpperCase();
    final hargaJual = double.tryParse(_hargaJualCtrl.text.trim()) ?? 0;
    final hargaPokok = double.tryParse(_hargaPokokCtrl.text.trim());
    final stok = int.tryParse(_stokAwalCtrl.text.trim()) ?? 0;
    final buffer = int.tryParse(_bufferCtrl.text.trim());
    final minGrosir = int.tryParse(_minPembelianCtrl.text.trim());
    final hargaGrosir = double.tryParse(_hargaPartialCtrl.text.trim());

    if (nama.isEmpty || sku.isEmpty) {
      snack(context, 'Nama material dan SKU wajib diisi');
      return null;
    }
    if (hargaJual <= 0) {
      snack(context, 'Harga jual eceran wajib diisi (lebih dari 0)');
      return null;
    }
    if (context.read<AdminProvider>().skuExists(sku) ||
        SharedProductStore.instance.skuExists(sku)) {
      snack(context, 'SKU "$sku" sudah dipakai produk lain');
      return null;
    }

    final unit = _satuanUnitMap[_selectedSatuan] ?? 'pcs';
    return Product(
      name: nama,
      sku: sku,
      gudang: _selectedGudang,
      unit: unit,
      harga: hargaJual,
      hargaPokok: hargaPokok,
      hargaGrosir: _hargaPartialOn ? hargaGrosir : null,
      minGrosir: _hargaPartialOn ? minGrosir : null,
      grosirLabel: _hargaPartialOn && hargaGrosir != null
          ? 'Grosir (≥${minGrosir ?? 1} $unit)'
          : null,
      stok: stok,
      minBuffer: buffer,
      kategori: _kategoriKatalogMap[_selectedKategori] ?? 'Lainnya',
      promoLabel: _promoOn
          ? 'Promo Diskon ${_promoPersenCtrl.text.trim()}%'
          : null,
      deskripsi: _deskripsiCtrl.text.trim().isEmpty
          ? null
          : _deskripsiCtrl.text.trim(),
      imageBytes: List.unmodifiable(_fotoBytes),
    );
  }

  Future<void> _simpan({required bool draft}) async {
    final p = _buildProduct();
    if (p == null) return;

    // Simpan ke AdminProvider (katalog admin)
    context.read<AdminProvider>().addProduct(p, draft: draft);

    // Jika bukan draft dan toggle online aktif → push ke SharedProductStore
    // agar app user langsung melihat produk baru.
    if (!draft && _onlineMandorOn) {
      final catUser = _adminCatToUserCat[_selectedKategori] ?? 'Material Dasar';
      final subCat = _adminSubCatMap[_selectedKategori] ?? _selectedKategori;
      final hargaDiskon = double.tryParse(_promoPersenCtrl.text.trim());
      final diskonPct = _promoOn && hargaDiskon != null ? hargaDiskon : 0.0;
      final finalPrice = _promoOn && diskonPct > 0
          ? p.harga * (1 - diskonPct / 100)
          : null;
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: AdminFirebaseOptions.currentPlatform,
          ).timeout(const Duration(seconds: 20));
        }
        await SharedProductStore.instance.addProduct(
          SharedProduct(
            id: 'admin-${p.sku}-${DateTime.now().millisecondsSinceEpoch}',
            name: p.name,
            brand: 'Toko Tunas Harapan',
            category: catUser,
            subCategory: subCat,
            description: p.deskripsi ?? p.name,
            price: p.harga,
            discountPrice: finalPrice,
            discountPercent: diskonPct,
            unit: p.unit,
            stock: p.stok,
            minOrder: 1,
            hargaGrosir: p.hargaGrosir,
            minGrosir: p.minGrosir,
            grosirLabel: p.grosirLabel,
            minBuffer: p.minBuffer,
            gudang: p.gudang,
            sku: p.sku,
            hargaPokok: p.hargaPokok,
            promoLabel: p.promoLabel,
            deskripsi: p.deskripsi,
            bobot: double.tryParse(_bobotCtrl.text.trim()),
            photoBytes: p.imageBytes,
            kasirOn: _kasirOn,
            onlineOn: _onlineMandorOn,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        Navigator.pop(context);
        snack(context, 'Produk tersimpan lokal, tetapi sinkronisasi gagal: $e');
        return;
      }
    }

    if (!mounted) return;
    Navigator.pop(context);
    snack(
      context,
      draft
          ? 'Draft "${p.name}" disimpan (${_fotoBytes.length} foto)'
          : 'Produk "${p.name}" diterbitkan ke katalog${_onlineMandorOn ? " & app user" : ""}',
    );
  }

  // Mapping kategori admin → kategori user (MockData.categories)
  static const _adminCatToUserCat = {
    'Semen & Mortar': 'Material Dasar',
    'Besi & Baja': 'Struktur',
    'Pasir & Agregat': 'Material Dasar',
    'Bata & Batako': 'Dinding',
    'Cat & Kimia': 'Finishing',
    'Pipa & Sanitasi': 'Plumbing',
    'Keramik & Granit': 'Finishing',
    'Atap': 'Atap',
    'Peralatan': 'Peralatan',
  };

  static const _adminSubCatMap = {
    'Cat & Kimia': 'Cat',
    'Keramik & Granit': 'Keramik',
  };

  void _resetForm() {
    setState(() {
      _namaMaterialCtrl.clear();
      _skuCtrl.clear();
      _hargaPokokCtrl.clear();
      _hargaJualCtrl.clear();
      _minPembelianCtrl.clear();
      _hargaPartialCtrl.clear();
      _stokAwalCtrl.clear();
      _bufferCtrl.clear();
      _bobotCtrl.clear();
      _deskripsiCtrl.clear();
      _fotoBytes.clear();
      _promoOn = false;
      _hargaPartialOn = true;
      _kasirOn = true;
      _onlineMandorOn = true;
      _selectedKategori = _kategoriList.first;
      _selectedSatuan = _satuanList.first;
      _selectedGudang = _gudangList.first;
      _selectedSupplier = _supplierList.first;
    });
    snack(context, 'Formulir direset');
  }

  double get _marginPercent {
    final pokok = double.tryParse(_hargaPokokCtrl.text.trim()) ?? 0;
    final jual = double.tryParse(_hargaJualCtrl.text.trim()) ?? 0;
    if (jual <= 0 || pokok <= 0) return 0;
    return ((jual - pokok) / pokok) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            _buildSection(
              number: '1',
              title: 'FOTO PRODUK & DOKUMENTASI FISIK',
              trailing: _badge(
                '${_fotoBytes.length}/5 Terisi',
                _fotoBytes.isNotEmpty ? _green : _orange,
              ),
              child: _buildFotoSection(),
            ),
            _buildSection(
              number: '2',
              title: 'IDENTITAS MATERIAL & BARCODE',
              child: _buildIdentitasSection(),
            ),
            _buildSection(
              number: '3',
              title: 'SATUAN MUATAN & LOGISTIK BERAT',
              child: _buildSatuanSection(),
            ),
            _buildSection(
              number: '4',
              title: 'HARGA, GROSIR & MARGIN',
              trailing: _badge('PPB 11% Included', _green),
              child: _buildHargaSection(),
            ),
            _buildSection(
              number: '5',
              title: 'INVENTORI FISIK & LOKASI RAK',
              child: _buildInventoriSection(),
            ),
            _buildSection(
              number: '6',
              title: 'KETERANGAN TEKNIS & KEPATUHAN SNI',
              child: _buildTeknisSection(),
            ),
            _buildSection(
              number: '7',
              title: 'DISTRIBUSI SALURAN PENJUALAN',
              child: _buildDistribusiSection(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AdminTheme.textPrimary,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tambah Material Baru',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AdminTheme.textPrimary,
            ),
          ),
          Text(
            'Katalog Depo · Toko Bangunan Tunas Harapan',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _simpan(draft: true),
          child: const Text(
            'Simpan\nDraft',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textPrimary,
              height: 1.2,
            ),
          ),
        ),
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.more_vert_rounded,
            color: AdminTheme.textPrimary,
          ),
          onSelected: (v) {
            if (v == 'reset') _resetForm();
            if (v == 'batal') Navigator.pop(context);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'reset', child: Text('Reset Formulir')),
            PopupMenuItem(value: 'batal', child: Text('Buang & Kembali')),
          ],
        ),
      ],
    );
  }

  // ── Section wrapper ─────────────────────────────────────────────────────
  Widget _buildSection({
    required String number,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 10, 0, 0),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: const Color(0xFF111827),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      number,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.textPrimary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: child,
          ),
        ],
      ),
    );
  }

  // ── 1. Foto ────────────────────────────────────────────────────────────
  Widget _buildFotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Maks. 5 foto (JPG, PNG, hingga 5MB). Foto pertama jadi gambar utama.',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // ── Tombol tambah foto ──────────────────────────────────────
              GestureDetector(
                onTap: () async {
                  if (_fotoBytes.length >= 5) {
                    snack(context, 'Maksimal 5 foto per material');
                    return;
                  }
                  final bytes = await showPickImageSheet(context);
                  if (bytes != null) {
                    setState(() {
                      _fotoBytes.add(bytes);
                    });
                  }
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _fotoBytes.isEmpty ? _orange : _border,
                      style: BorderStyle.solid,
                      width: _fotoBytes.isEmpty ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 26,
                        color: _fotoBytes.isEmpty ? _orange : Colors.grey[400],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _fotoBytes.isEmpty ? 'Upload Foto' : '+ Tambah',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: _fotoBytes.isEmpty
                              ? _orange
                              : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Thumbnail foto yang sudah diupload ──────────────────────
              ..._fotoBytes.asMap().entries.map((entry) {
                final idx = entry.key;
                final bytes = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Thumbnail gambar nyata
                      GestureDetector(
                        onTap: () => _showPhotoPreview(context, bytes, idx),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: idx == 0 ? _orange : _border,
                              width: idx == 0 ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Image.memory(bytes, fit: BoxFit.cover),
                          ),
                        ),
                      ),
                      // Label "Utama" untuk foto pertama
                      if (idx == 0)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 18,
                            decoration: BoxDecoration(
                              color: _orange.withValues(alpha: 0.85),
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(9),
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                'Utama',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Tombol hapus
                      Positioned(
                        right: -6,
                        top: -6,
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _fotoBytes.removeAt(idx);
                          }),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: _red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_fotoBytes.isEmpty)
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 13,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 6),
              Text(
                'Foto wajib diisi agar produk tampil di app user',
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ],
          )
        else
          Text(
            '${_fotoBytes.length} foto terlampir · tap foto untuk preview',
            style: TextStyle(fontSize: 10, color: Colors.grey[500]),
          ),
      ],
    );
  }

  void _showPhotoPreview(BuildContext context, Uint8List bytes, int idx) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
            if (idx > 0)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        final foto = _fotoBytes.removeAt(idx);
                        _fotoBytes.insert(0, foto);
                      });
                      Navigator.pop(ctx);
                      snack(context, 'Foto dijadikan gambar utama');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _orange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Jadikan Foto Utama',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── 2. Identitas ───────────────────────────────────────────────────────
  Widget _buildIdentitasSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(
          'Nama Material Bangunan',
          required: true,
          counter: '${_namaMaterialCtrl.text.length}/100',
        ),
        TextField(
          controller: _namaMaterialCtrl,
          maxLength: 100,
          onChanged: (_) => setState(() {}),
          decoration: _inputDecoration('cth: Semen Tiga Roda 50kg'),
        ),
        const SizedBox(height: 14),

        _fieldLabel('Kode SKU / Barcode Fisik', required: true),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _skuCtrl,
                decoration: _inputDecoration('cth: SAK-TR-50'),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => showScanDialog(
                context,
                onApply: (code) {
                  if (code.isEmpty) return;
                  setState(() => _skuCtrl.text = code.toUpperCase());
                  snack(context, 'SKU terisi dari scan: ${code.toUpperCase()}');
                },
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Scan',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Petugas dapat memakai scanner barcode bluetooth yang ada di area POS.',
          style: TextStyle(fontSize: 10, color: Colors.grey[400]),
        ),
        const SizedBox(height: 14),

        _fieldLabel('Kategori Material', trailing: 'Pilih 1 pilihan utama'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _kategoriList.map((k) {
            final active = k == _selectedKategori;
            return GestureDetector(
              onTap: () => setState(() => _selectedKategori = k),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: active ? const Color(0xFF111827) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? const Color(0xFF111827) : _border,
                  ),
                ),
                child: Text(
                  k,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AdminTheme.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── 3. Satuan ──────────────────────────────────────────────────────────
  Widget _buildSatuanSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Satuan Penjualan Utama'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _satuanList.map((s) {
            final active = s == _selectedSatuan;
            return GestureDetector(
              onTap: () => setState(() => _selectedSatuan = s),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: active ? _orange : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: active ? _orange : _border),
                ),
                child: Text(
                  s,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AdminTheme.textSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        _fieldLabel('Bobot Berat per Satuan (Kapasitas Muat Truk/Pickup)'),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _bobotCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: _inputDecoration('cth: 50'),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border),
              ),
              child: Text(
                'kg/${_satuanUnitMap[_selectedSatuan] ?? 'unit'}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Sistem otomatis menghitung beban muat Colt Diesel / Engkel saat checkout.',
          style: TextStyle(fontSize: 10, color: Colors.grey[400]),
        ),
      ],
    );
  }

  // ── 4. Harga ───────────────────────────────────────────────────────────
  Widget _buildHargaSection() {
    final margin = _marginPercent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Harga Pokok (HPP)'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _hargaPokokCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: _inputDecoration('cth: 60000', prefix: 'Rp'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Harga Jual Eceran', required: true),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _hargaJualCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: _inputDecoration('cth: 69500', prefix: 'Rp'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFECFDF5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.trending_up_rounded,
                size: 14,
                color: margin > 0 ? _green : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                'Margin Kotor:  ',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              Text(
                '${margin.toStringAsFixed(2)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: margin > 0 ? _green : Colors.grey,
                ),
              ),
              const Spacer(),
              Text(
                margin > 0
                    ? 'Untung ${fmtRp((double.tryParse(_hargaJualCtrl.text) ?? 0) - (double.tryParse(_hargaPokokCtrl.text) ?? 0))}/unit'
                    : 'Isi HPP & harga jual',
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Checkbox(
              value: _hargaPartialOn,
              onChanged: (v) => setState(() => _hargaPartialOn = v!),
              activeColor: _blue,
              side: BorderSide(color: Colors.grey[400]!),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'Aktifkan Harga Partial / Grosir Proyek',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _showTierDialog(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Volume Tier',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _blue,
                  ),
                ),
              ),
            ),
          ],
        ),

        if (_hargaPartialOn) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Min. Pembelian',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _minPembelianCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration('cth: 50'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga Partial / Unit',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _hargaPartialCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _inputDecoration('cth: 67000', prefix: 'Rp'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],

        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Skema Diskon Khusus / Flash Sale',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Aktifkan promo harga pada periode waktu tertentu.',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _promoOn,
                    onChanged: (v) => setState(() => _promoOn = v),
                    activeThumbColor: _orange,
                  ),
                ],
              ),
              if (_promoOn) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promoPersenCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _inputDecoration('Diskon %', prefix: '%'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _promoPeriodeCtrl,
                        decoration: _inputDecoration('Periode promo'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showTierDialog(BuildContext context) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Skema Volume Tier', style: TextStyle(fontSize: 16)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• Tier 1 (Eceran): harga jual normal per unit.'),
            SizedBox(height: 6),
            Text(
              '• Tier 2 (Grosir): min. pembelian sesuai kolom "Min. Pembelian" mendapat harga partial.',
            ),
            SizedBox(height: 6),
            Text(
              '• Tier 3 (Proyek/Kontrak): harga dikunci per rit truk untuk order mandor.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  // ── 5. Inventori ───────────────────────────────────────────────────────
  Widget _buildInventoriSection() {
    final unit = _satuanUnitMap[_selectedSatuan] ?? 'unit';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Stok Awal Fisik'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _stokAwalCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _inputDecoration('cth: 100'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Buffer Min. (Alert)'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _bufferCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _inputDecoration('cth: 25'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Stok awal & buffer dalam satuan $unit.',
          style: TextStyle(fontSize: 10, color: Colors.grey[400]),
        ),
        const SizedBox(height: 14),

        _fieldLabel('Lokasi Penyimpanan Fisik Gudang'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedGudang,
          isExpanded: true,
          items: _gudangList
              .map(
                (g) => DropdownMenuItem(
                  value: g,
                  child: Text(
                    g,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedGudang = v!),
          decoration: _dropdownDecoration(),
        ),
        const SizedBox(height: 14),

        _fieldLabel('Supplier Rekanan Utama'),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedSupplier,
          isExpanded: true,
          items: _supplierList
              .map(
                (s) => DropdownMenuItem(
                  value: s,
                  child: Text(
                    s,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedSupplier = v!),
          decoration: _dropdownDecoration(),
        ),
        TextButton.icon(
          onPressed: () => snack(
            context,
            'Supplier default untuk PO restok produk ini: $_selectedSupplier',
          ),
          icon: const Icon(Icons.info_outline_rounded, size: 14),
          label: const Text(
            'Lihat info supplier PO',
            style: TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  // ── 6. Teknis ──────────────────────────────────────────────────────────
  Widget _buildTeknisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Deskripsi & Petunjuk Aplikasi'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _deskripsiCtrl,
          maxLines: 3,
          decoration: _inputDecoration('Deskripsi singkat pemakaian material'),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _sniBadge(Icons.verified_outlined, 'Standar SNI 2049:2015', _green),
            _sniBadge(Icons.local_shipping_outlined, 'Ready Kirim Truk', _blue),
          ],
        ),
        const SizedBox(height: 8),
        _sniBadge(
          Icons.warning_amber_rounded,
          'Ketentuan Izin Pembuangan Limbah',
          _orange,
        ),
      ],
    );
  }

  // ── 7. Distribusi ──────────────────────────────────────────────────────
  Widget _buildDistribusiSection() {
    return Column(
      children: [
        _distribusiRow(
          icon: Icons.point_of_sale_rounded,
          iconColor: _orange,
          title: 'Tampilkan di Kasir POS Langsung',
          sub: _kasirOn
              ? 'Produk aktif langsung ada di aplikasi kasir fisik'
              : 'Produk disembunyikan dari kasir fisik',
          value: _kasirOn,
          onChanged: (v) => setState(() => _kasirOn = v),
        ),
        const Divider(height: 20, color: Color(0xFFF3F4F6)),
        _distribusiRow(
          icon: Icons.people_outline_rounded,
          iconColor: _blue,
          title: 'Tersedia untuk Order Online Mandor',
          sub: _onlineMandorOn
              ? 'Bisa di-order kontraktor / langganan via aplikasi mandor.'
              : 'Hanya dijual langsung di depo.',
          value: _onlineMandorOn,
          onChanged: (v) => setState(() => _onlineMandorOn = v),
        ),
      ],
    );
  }

  // ── Bottom bar ─────────────────────────────────────────────────────────
  Widget _buildBottomBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: () => _simpan(draft: true),
            icon: const Icon(Icons.bookmark_border_rounded, size: 16),
            label: const Text(
              'Draft',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _border),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _simpan(draft: false),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
              label: const Text(
                'Simpan & Terbitkan Produk',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helper widgets ─────────────────────────────────────────────────────

  InputDecoration _inputDecoration(String hint, {String? prefix}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefix,
      counterText: '',
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 12),
      prefixStyle: const TextStyle(fontSize: 12, color: AdminTheme.textPrimary),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AdminTheme.primary, width: 1.5),
      ),
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AdminTheme.primary, width: 1.5),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _fieldLabel(
    String label, {
    bool required = false,
    String? counter,
    String? trailing,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AdminTheme.textPrimary,
          ),
        ),
        if (required)
          const Text(' *', style: TextStyle(color: _red, fontSize: 12)),
        const Spacer(),
        if (counter != null)
          Text(
            counter,
            style: TextStyle(fontSize: 10, color: Colors.grey[400]),
          ),
        if (trailing != null)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              trailing,
              style: TextStyle(fontSize: 10, color: Colors.grey[400]),
            ),
          ),
      ],
    );
  }

  Widget _sniBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _distribusiRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String sub,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Text(
                sub,
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged, activeThumbColor: iconColor),
      ],
    );
  }
}
