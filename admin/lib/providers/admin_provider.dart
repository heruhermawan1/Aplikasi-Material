import 'package:flutter/material.dart';
import 'package:matrial_shared/matrial_shared.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../models/store_models.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider() {
    SharedOrderStore.instance.addListener(_onSharedStoreChanged);
    SharedArmadaStore.instance.addListener(_onSharedStoreChanged);
  }

  void _onSharedStoreChanged() => notifyListeners();

  @override
  void dispose() {
    SharedOrderStore.instance.removeListener(_onSharedStoreChanged);
    SharedArmadaStore.instance.removeListener(_onSharedStoreChanged);
    super.dispose();
  }
  // ── Navigasi tab AdminShell ─────────────────────────────────────────────
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  // ── Auth ────────────────────────────────────────────────────────────────
  String _adminName = '';
  String _adminEmail = '';
  String _adminRole = 'staff'; // owner | manager | staff | kasir

  String get adminName => _adminName;
  String get adminEmail => _adminEmail;
  String get adminRole => _adminRole;
  bool get isLoggedIn => _adminName.isNotEmpty;
  bool get isOwner => _adminRole == 'owner';
  bool get isManager => _adminRole == 'owner' || _adminRole == 'manager';

  void login({
    required String name,
    required String email,
    String role = 'staff',
  }) {
    _adminName = name;
    _adminEmail = email;
    _adminRole = role;
    notifyListeners();
  }

  void logout() {
    _adminName = '';
    _adminEmail = '';
    _adminRole = 'staff';
    notifyListeners();
  }

  // ── Katalog produk ─────────────────────────────────────────────────────
  final List<Product> _products = [
    // ── Material Dasar ───────────────────────────────────────────────────────
    const Product(
      name: 'Semen Portland Tiga Roda 50kg',
      sku: 'SAK-TR-50',
      gudang: 'Gudang A-02',
      unit: 'sak',
      harga: 78000,
      hargaPokok: 68000,
      hargaGrosir: 72000,
      minGrosir: 51,
      grosirLabel: 'Grosir (≥51 sak)',
      stok: 250,
      minBuffer: 50,
      kategori: 'Semen & Mortar',
      imageUrl: 'assets/images/semen_tiga_roda_pcc.jpg',
      deskripsi:
          'Semen Portland tipe I berkualitas tinggi untuk berbagai konstruksi bangunan.',
    ),
    const Product(
      name: 'Semen Putih Tiga Roda 40kg',
      sku: 'SAK-TR-PUT',
      gudang: 'Gudang A-02',
      unit: 'sak',
      harga: 88000,
      hargaPokok: 78000,
      hargaGrosir: 84000,
      minGrosir: 11,
      grosirLabel: 'Grosir (≥11 sak)',
      stok: 120,
      minBuffer: 25,
      kategori: 'Semen & Mortar',
      imageUrl: 'assets/images/semen_tiga_roda_putih.jpg',
      deskripsi:
          'Semen putih untuk finishing, nat keramik, dan dekorasi dinding.',
    ),
    const Product(
      name: 'Semen Portland Jenis V Tiga Roda 40kg',
      sku: 'SAK-TR-V',
      gudang: 'Gudang A-02',
      unit: 'sak',
      harga: 99000,
      hargaPokok: 86000,
      hargaGrosir: 94000,
      minGrosir: 11,
      grosirLabel: 'Grosir (≥11 sak)',
      stok: 80,
      minBuffer: 20,
      kategori: 'Semen & Mortar',
      imageUrl: 'assets/images/semen_tiga_roda_v.png',
      promoLabel: 'Diskon 10%',
      deskripsi: 'Semen Portland Jenis V tahan sulfat tinggi.',
    ),
    const Product(
      name: 'Pasir Beton Halus 1 m³',
      sku: 'PSR-BET-01',
      gudang: 'Depo Pasir Terbuka',
      unit: 'm³',
      harga: 250000,
      hargaPokok: 200000,
      hargaGrosir: 210000,
      minGrosir: 6,
      grosirLabel: 'Grosir (≥6 m³)',
      stok: 80,
      minBuffer: 10,
      kategori: 'Pasir & Agregat',
      imageUrl: 'assets/images/batu_split.png',
      orderSatuan: 'Order Rit Truk (7 m³)',
      hargaRit: 1750000,
      isRit: true,
      deskripsi: 'Pasir beton halus berkualitas, bebas lumpur.',
    ),
    // ── Besi & Baja ──────────────────────────────────────────────────────────
    const Product(
      name: 'Besi Beton Polos SNI 10mm 12m',
      sku: 'BSI-PL-10',
      gudang: 'Gudang Besi Rak B',
      unit: 'btg',
      harga: 78000,
      hargaPokok: 68000,
      hargaGrosir: 74000,
      minGrosir: 51,
      grosirLabel: 'Grosir (≥51 btg)',
      stok: 400,
      minBuffer: 50,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/besi_beton_polos.jpg',
      deskripsi: 'Besi beton polos SNI diameter 10mm panjang 12m.',
    ),
    const Product(
      name: 'Besi Beton Ulir SNI 13mm 12m',
      sku: 'BSI-UL-13',
      gudang: 'Gudang Besi Rak B',
      unit: 'btg',
      harga: 135000,
      hargaPokok: 118000,
      hargaGrosir: 128000,
      minGrosir: 51,
      grosirLabel: 'Grosir (≥51 btg)',
      stok: 350,
      minBuffer: 50,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Besi_beton_ulir.jpg',
      deskripsi: 'Besi beton ulir SNI diameter 13mm panjang 12m.',
    ),
    const Product(
      name: 'Wiremesh M6 2.1x5.4m',
      sku: 'WMH-M6-01',
      gudang: 'Gudang Besi Rak B',
      unit: 'lbr',
      harga: 290000,
      hargaPokok: 250000,
      hargaGrosir: 270000,
      minGrosir: 21,
      grosirLabel: 'Grosir (≥21 lbr)',
      stok: 150,
      minBuffer: 20,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/wiremesh.jpg',
      promoLabel: 'Diskon 9%',
      deskripsi: 'Wiremesh besi diameter 6mm untuk tulangan pelat lantai.',
    ),
    const Product(
      name: 'Plat Besi 4mm 120x240cm',
      sku: 'PLT-BSI-4',
      gudang: 'Gudang Besi Rak B',
      unit: 'lbr',
      harga: 580000,
      hargaPokok: 500000,
      hargaGrosir: 550000,
      minGrosir: 6,
      grosirLabel: 'Grosir (≥6 lbr)',
      stok: 80,
      minBuffer: 10,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Plat_besi.jpg',
      promoLabel: 'Diskon 11%',
      deskripsi: 'Plat besi hitam tebal 4mm ukuran 120×240cm.',
    ),
    const Product(
      name: 'Besi Hollow 40x40x2mm 6m',
      sku: 'BSI-HOL-40',
      gudang: 'Gudang Besi Rak B',
      unit: 'btg',
      harga: 125000,
      hargaPokok: 108000,
      stok: 200,
      minBuffer: 20,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Besi_hollow.jpg',
      deskripsi: 'Besi hollow kotak 40x40mm tebal 2mm panjang 6m.',
    ),
    const Product(
      name: 'Besi Siku 50x50x5mm 6m',
      sku: 'BSI-SIK-50',
      gudang: 'Gudang Besi Rak B',
      unit: 'btg',
      harga: 165000,
      hargaPokok: 142000,
      hargaGrosir: 155000,
      minGrosir: 21,
      grosirLabel: 'Grosir (≥21 btg)',
      stok: 180,
      minBuffer: 20,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Besi_siku.jpg',
      deskripsi: 'Besi siku sama sisi 50x50mm tebal 5mm panjang 6m.',
    ),
    const Product(
      name: 'Besi Kanal C 75x45x3mm 6m',
      sku: 'BSI-KNL-75',
      gudang: 'Gudang Besi Rak B',
      unit: 'btg',
      harga: 185000,
      hargaPokok: 160000,
      stok: 120,
      minBuffer: 15,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Besi_kanal_C.jpg',
      deskripsi: 'Besi kanal C untuk rangka konstruksi baja ringan.',
    ),
    const Product(
      name: 'Kawat Bendrat 1kg',
      sku: 'KWT-BND-01',
      gudang: 'Gudang A-02',
      unit: 'kg',
      harga: 18000,
      hargaPokok: 14000,
      hargaGrosir: 15000,
      minGrosir: 51,
      grosirLabel: 'Grosir (≥51 kg)',
      stok: 500,
      minBuffer: 50,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Kawat_bendrat.jpg',
      deskripsi: 'Kawat ikat besi 1kg untuk pengecoran.',
    ),
    const Product(
      name: 'Kawat Duri Galvanis 50m',
      sku: 'KWT-DRI-50',
      gudang: 'Gudang A-02',
      unit: 'roll',
      harga: 145000,
      hargaPokok: 120000,
      hargaGrosir: 135000,
      minGrosir: 6,
      grosirLabel: 'Grosir (≥6 roll)',
      stok: 60,
      minBuffer: 10,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Kawat_duri.jpg',
      deskripsi: 'Kawat duri galvanis roll 50m untuk pagar.',
    ),
    const Product(
      name: 'Pipa Galvanis 1 inch 6m',
      sku: 'PIP-GLV-1',
      gudang: 'Gudang Pipa D-01',
      unit: 'btg',
      harga: 95000,
      hargaPokok: 80000,
      hargaGrosir: 88000,
      minGrosir: 21,
      grosirLabel: 'Grosir (≥21 btg)',
      stok: 300,
      minBuffer: 30,
      kategori: 'Besi & Baja',
      imageUrl: 'assets/images/Pipa_galvanis.jpg',
      deskripsi: 'Pipa besi galvanis 1 inch panjang 6m tahan karat.',
    ),
    // ── Bata & Dinding ───────────────────────────────────────────────────────
    const Product(
      name: 'Bata Merah Press 5x11x22cm',
      sku: 'BTA-MRH-01',
      gudang: 'Gudang C-01',
      unit: 'pcs',
      harga: 1200,
      hargaPokok: 950,
      hargaGrosir: 1000,
      minGrosir: 501,
      grosirLabel: 'Grosir (≥501 pcs)',
      stok: 10000,
      minBuffer: 1000,
      kategori: 'Bata & Batako',
      imageUrl: 'assets/images/Bata_Merah.jpg',
      deskripsi: 'Bata merah press berkualitas tinggi ukuran standar SNI.',
    ),
    const Product(
      name: 'Bata Ringan (Hebel) AAC 10cm',
      sku: 'BTA-HBL-10',
      gudang: 'Gudang C-01',
      unit: 'pcs',
      harga: 11500,
      hargaPokok: 9500,
      hargaGrosir: 10800,
      minGrosir: 200,
      grosirLabel: 'Grosir (≥200 pcs)',
      stok: 3000,
      minBuffer: 500,
      kategori: 'Bata & Batako',
      imageUrl: 'assets/images/Bata_Ringan_Tebal_10_cm.jpg',
      promoLabel: 'Diskon 8%',
      deskripsi: 'Bata ringan AAC 10cm. Hemat semen & plester hingga 50%.',
    ),
    const Product(
      name: 'Batako Press 10x20x40cm',
      sku: 'BTA-PRE-10',
      gudang: 'Gudang C-01',
      unit: 'pcs',
      harga: 3500,
      hargaPokok: 2800,
      hargaGrosir: 3200,
      minGrosir: 200,
      grosirLabel: 'Grosir (≥200 pcs)',
      stok: 5000,
      minBuffer: 500,
      kategori: 'Bata & Batako',
      imageUrl: 'assets/images/Batako.jpg',
      deskripsi: 'Batako press padat dan kuat, ukuran standar.',
    ),
    const Product(
      name: 'Panel GRC Board 120x240cm',
      sku: 'GRC-PNL-01',
      gudang: 'Gudang C-01',
      unit: 'lbr',
      harga: 168000,
      hargaPokok: 140000,
      hargaGrosir: 155000,
      minGrosir: 10,
      grosirLabel: 'Grosir (≥10 lbr)',
      stok: 250,
      minBuffer: 30,
      kategori: 'Bata & Batako',
      imageUrl: 'assets/images/papan_grc.png',
      promoLabel: 'Diskon 9%',
      deskripsi: 'Panel GRC board untuk dinding partisi & plafon.',
    ),
    // ── Cat & Finishing ──────────────────────────────────────────────────────
    const Product(
      name: 'Cat Tembok Dulux 5kg',
      sku: 'CAT-DLX-5K',
      gudang: 'Rak Cat C-01',
      unit: 'kg',
      harga: 145000,
      hargaPokok: 118000,
      stok: 75,
      minBuffer: 15,
      kategori: 'Cat & Kimia',
      imageUrl: 'assets/images/Cat_Water_Based.jpg',
      deskripsi: 'Cat tembok interior premium tahan lama.',
    ),
    const Product(
      name: 'Cat Waterproofing No Drop 4kg',
      sku: 'CAT-WPF-4K',
      gudang: 'Rak Cat C-01',
      unit: 'kg',
      harga: 165000,
      hargaPokok: 138000,
      hargaGrosir: null,
      stok: 55,
      minBuffer: 10,
      kategori: 'Cat & Kimia',
      imageUrl: 'assets/images/Cat_Waterproofing.jpg',
      promoLabel: 'Diskon 11%',
      deskripsi: 'Cat pelapis anti bocor untuk atap dak beton.',
    ),
    const Product(
      name: 'Cat Besi Anti Karat 1kg Avian',
      sku: 'CAT-BSI-1K',
      gudang: 'Rak Cat C-01',
      unit: 'kg',
      harga: 55000,
      hargaPokok: 44000,
      stok: 90,
      minBuffer: 15,
      kategori: 'Cat & Kimia',
      imageUrl: 'assets/images/Cat_Besi.jpg',
      promoLabel: 'Diskon 15%',
      deskripsi: 'Cat besi anti karat tahan cuaca ekstrem.',
    ),
    // ── Pipa & Sanitasi ──────────────────────────────────────────────────────
    const Product(
      name: 'Pipa PVC Tipe AW 4" x 4m Rucika',
      sku: 'PVC-AW-4',
      gudang: 'Gudang Pipa D-01',
      unit: 'btg',
      harga: 68000,
      hargaPokok: 56000,
      hargaGrosir: 62000,
      minGrosir: 20,
      grosirLabel: 'Grosir (≥20 btg)',
      stok: 300,
      minBuffer: 30,
      kategori: 'Pipa & Sanitasi',
      imageUrl: 'assets/images/Pipa_Tipe_AW.jpg',
      deskripsi: 'Pipa PVC type AW tekanan tinggi diameter 4 inch.',
    ),
    const Product(
      name: 'Pipa PVC Tipe C 2" x 4m Rucika',
      sku: 'PVC-C-2',
      gudang: 'Gudang Pipa D-01',
      unit: 'btg',
      harga: 32000,
      hargaPokok: 25000,
      stok: 450,
      minBuffer: 50,
      kategori: 'Pipa & Sanitasi',
      imageUrl: 'assets/images/Pipa_Tipe_C.jpg',
      deskripsi: 'Pipa PVC type C untuk saluran air kotor.',
    ),
    const Product(
      name: 'Pipa HDPE PN10 1" x 100m Wavin',
      sku: 'HDPE-PN10-1',
      gudang: 'Gudang Pipa D-01',
      unit: 'roll',
      harga: 440000,
      hargaPokok: 370000,
      hargaGrosir: 410000,
      minGrosir: 5,
      grosirLabel: 'Grosir (≥5 roll)',
      stok: 85,
      minBuffer: 10,
      kategori: 'Pipa & Sanitasi',
      imageUrl: 'assets/images/Pipa_HDPE.jpg',
      promoLabel: 'Diskon 9%',
      deskripsi: 'Pipa HDPE PN10 fleksibel untuk distribusi air bersih.',
    ),
    const Product(
      name: 'Floor Drain Stainless 10x10cm TOTO',
      sku: 'FLD-SS-10',
      gudang: 'Rak Sanitasi E-01',
      unit: 'pcs',
      harga: 35000,
      hargaPokok: 26000,
      hargaGrosir: 30000,
      minGrosir: 12,
      grosirLabel: 'Grosir (≥12 pcs)',
      stok: 350,
      minBuffer: 50,
      kategori: 'Pipa & Sanitasi',
      imageUrl: 'assets/images/Floor_Drain.jpg',
      deskripsi: 'Floor drain stainless steel anti karat 10x10cm.',
    ),
    // ── Atap ─────────────────────────────────────────────────────────────────
    const Product(
      name: 'Spandek Galvalum 0.35mm',
      sku: 'ATF-SPD-035',
      gudang: 'Gudang D-02',
      unit: 'lbr',
      harga: 95000,
      hargaPokok: 80000,
      hargaGrosir: 88000,
      minGrosir: 30,
      grosirLabel: 'Grosir (≥30 lbr)',
      stok: 450,
      minBuffer: 50,
      kategori: 'Atap',
      imageUrl: 'assets/images/atap_spandek.jpg',
      promoLabel: 'Promo Aktif',
      deskripsi: 'Atap spandek galvalum 0.35mm tahan korosi.',
    ),
    const Product(
      name: 'Seng Gelombang BJLS 0.20mm',
      sku: 'ATF-SNG-02',
      gudang: 'Gudang D-02',
      unit: 'lbr',
      harga: 65000,
      hargaPokok: 54000,
      hargaGrosir: 60000,
      minGrosir: 50,
      grosirLabel: 'Grosir (≥50 lbr)',
      stok: 800,
      minBuffer: 80,
      kategori: 'Atap',
      imageUrl: 'assets/images/seng.jpg',
      promoLabel: 'Diskon 10%',
      deskripsi: 'Seng gelombang BJLS 0.20mm anti karat.',
    ),
    const Product(
      name: 'Atap UPVC Transparan 210cm Alderon',
      sku: 'ATF-UPV-210',
      gudang: 'Gudang D-02',
      unit: 'lbr',
      harga: 130000,
      hargaPokok: 108000,
      hargaGrosir: 120000,
      minGrosir: 15,
      grosirLabel: 'Grosir (≥15 lbr)',
      stok: 300,
      minBuffer: 30,
      kategori: 'Atap',
      imageUrl: 'assets/images/atap_UPVC.jpg',
      promoLabel: 'Diskon 10%',
      deskripsi: 'Atap UPVC transparan anti UV, ringan untuk kanopi.',
    ),
    // ── Keramik & Granit ─────────────────────────────────────────────────────
    const Product(
      name: 'Keramik Standar Putih Glossy 40x40cm',
      sku: 'KRM-GLO-40',
      gudang: 'Gudang Keramik F-01',
      unit: 'dus',
      harga: 85000,
      hargaPokok: 70000,
      hargaGrosir: 78000,
      minGrosir: 10,
      grosirLabel: 'Grosir (≥10 dus)',
      stok: 350,
      minBuffer: 50,
      kategori: 'Keramik & Granit',
      imageUrl: 'assets/images/Glossy.jpg',
      promoLabel: 'Diskon 11%',
      deskripsi: 'Keramik lantai putih glossy 40x40cm (6 pcs/dus).',
    ),
    const Product(
      name: 'Keramik Motif Kayu 20x80cm Roman',
      sku: 'KRM-KAY-80',
      gudang: 'Gudang Keramik F-01',
      unit: 'dus',
      harga: 148000,
      hargaPokok: 122000,
      hargaGrosir: 138000,
      minGrosir: 10,
      grosirLabel: 'Grosir (≥10 dus)',
      stok: 220,
      minBuffer: 30,
      kategori: 'Keramik & Granit',
      imageUrl: 'assets/images/Motif_Kayu.jpg',
      promoLabel: 'Diskon 10%',
      deskripsi: 'Keramik motif kayu natural 20x80cm (5 pcs/dus).',
    ),
    const Product(
      name: 'Granit Tile Speckle 60x60cm Niro',
      sku: 'GRT-SPK-60',
      gudang: 'Gudang Keramik F-01',
      unit: 'dus',
      harga: 285000,
      hargaPokok: 240000,
      hargaGrosir: 265000,
      minGrosir: 10,
      grosirLabel: 'Grosir (≥10 dus)',
      stok: 120,
      minBuffer: 20,
      kategori: 'Keramik & Granit',
      imageUrl: 'assets/images/Granit_Tile.jpg',
      promoLabel: 'Diskon 11%',
      deskripsi: 'Granit tile keras, tahan gores, cocok area komersial.',
    ),
    const Product(
      name: 'Keramik Outdoor Anti Slip 40x40cm',
      sku: 'KRM-OUT-40',
      gudang: 'Gudang Keramik F-01',
      unit: 'dus',
      harga: 110000,
      hargaPokok: 90000,
      hargaGrosir: 100000,
      minGrosir: 10,
      grosirLabel: 'Grosir (≥10 dus)',
      stok: 280,
      minBuffer: 30,
      kategori: 'Keramik & Granit',
      imageUrl: 'assets/images/Kasar.jpg',
      deskripsi: 'Keramik outdoor anti slip untuk teras dan carport.',
    ),
  ];

  List<Product> get products =>
      List.unmodifiable(_products.where((p) => p.active && !p.draft));
  List<Product> get allProducts => List.unmodifiable(_products);
  int get draftCount => _products.where((p) => p.draft).length;
  List<Product> get criticalProducts =>
      products.where((p) => p.isKritis).toList();

  double get stockValuation =>
      products.fold(0.0, (sum, p) => sum + p.harga * p.stok);

  void addProduct(Product p, {bool draft = false}) {
    _products.insert(0, p.copyWith(active: true, draft: draft));
    _audit(
      draft
          ? 'Draft produk disimpan: ${p.name}'
          : 'Produk baru diterbitkan: ${p.name}',
    );
    notifyListeners();
  }

  Product? findBySku(String sku) {
    try {
      return _products.firstWhere((p) => p.sku == sku);
    } catch (_) {
      return null;
    }
  }

  bool skuExists(String sku) => findBySku(sku) != null;

  void updatePrice(String sku, double newPrice) {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i < 0) return;
    _products[i] = _products[i].copyWith(harga: newPrice);
    _audit('Harga ${_products[i].name} diubah menjadi Rp ${newPrice.toInt()}');
    notifyListeners();
  }

  void adjustStock(String sku, int delta, String reason) {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i < 0) return;
    final p = _products[i];
    final newStok = (p.stok + delta).clamp(0, 1000000);
    _products[i] = p.copyWith(stok: newStok);
    SharedProductStore.instance.updateStock(sku, delta);
    _audit(
      'Stok ${p.name} ${delta >= 0 ? '+' : ''}$delta ${p.unit} ($reason) → sisa $newStok',
    );
    notifyListeners();
  }

  void setStock(String sku, int newStok) {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i < 0) return;
    final p = _products[i];
    _products[i] = p.copyWith(stok: newStok);
    _audit('Stok opname: ${p.name} disesuaikan sistem → $newStok ${p.unit}');
    notifyListeners();
  }

  void deactivateProduct(String sku) {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i < 0) return;
    final p = _products[i];
    _products[i] = p.copyWith(active: false);
    SharedProductStore.instance.removeProduct(sku);
    _audit('Produk dinonaktifkan dari katalog: ${p.name}');
    notifyListeners();
  }

  // ── Pesanan ─────────────────────────────────────────────────────────────
  final List<AdminOrder> _orders = [
    AdminOrder(
      no: 'HORD-8821',
      customer: 'Bpk. Hendro',
      customerDesc: 'Mandor Proyek, Ruko Fatmawati',
      items: '20 Sak Semen Gresik 50kg (1 Ton)',
      total: 1440000,
      status: 'Siap Muat',
      location: 'Gudang Depo 01',
      timeLabel: '10 menit yang lalu',
      phone: '0812-1111-2222',
    ),
    AdminOrder(
      no: 'HORD-8820',
      customer: 'Ibu Ratna',
      customerDesc: 'Renovasi Rumah Pondok Indah',
      items: '1 m³ Pasir Cor + 2 Big Bag 12mm',
      total: 890000,
      status: 'Dalam Rute',
      location: 'Supir: Pak Wardi (GranMax)',
      timeLabel: '24 menit yang lalu',
      phone: '0812-3333-4444',
      armada: 'GranMax Pick-up (B 6161 TAB)',
      payment: 'Transfer',
    ),
    AdminOrder(
      no: 'HORD-8819',
      customer: 'Pak Darto',
      customerDesc: 'Borongan Rumah 2 Lantai, Cibubur',
      items: '50 Btg Besi Beton 10mm',
      total: 627000,
      status: 'Dikirim',
      location: 'Truk Canter (B 9102 UY)',
      timeLabel: '2 jam yang lalu',
      phone: '0812-5555-6666',
      armada: 'Truk Canter (B 9102 UY)',
      payment: 'Tunai',
    ),
    AdminOrder(
      no: 'HORD-8818',
      customer: 'CV Maju Jaya',
      customerDesc: 'Kontraktor, Proyek Perumahan Sentul',
      items: '5 Lbr Wiremesh M6',
      total: 1450000,
      status: 'Selesai',
      location: 'Sudah diterima pelanggan',
      timeLabel: 'Kemarin, 16:20',
      phone: '021-7788-9900',
      payment: 'Transfer',
    ),
    AdminOrder(
      no: 'HORD-8817',
      customer: 'Bpk. Surya',
      customerDesc: 'Renovasi Dapur, Pasar Minggu',
      items: '3 Kaleng Cat WP No Drop',
      total: 495000,
      status: 'Menunggu',
      location: 'Menunggu konfirmasi pembayaran',
      timeLabel: '35 menit yang lalu',
      phone: '0812-7777-8888',
      payment: 'QRIS',
    ),
    AdminOrder(
      no: 'HORD-8816',
      customer: 'Ibu Dewi',
      customerDesc: 'Rumah Tangga, Lenteng Agung',
      items: '100 Pcs Keramik 60x60',
      total: 825000,
      status: 'Batal',
      location: 'Dibatalkan pelanggan',
      timeLabel: 'Kemarin, 09:05',
      phone: '0812-9999-0000',
    ),
  ];

  int _nextOrderNo = 8822;

  List<AdminOrder> get orders {
    final synced = SharedOrderStore.instance.orders.map(_toAdminOrder).toList();
    final syncedNos = synced.map((o) => o.no).toSet();
    final localOnly = _orders.where((o) => !syncedNos.contains(o.no));
    return List.unmodifiable([...synced, ...localOnly]);
  }

  static AdminOrder _toAdminOrder(SharedOrder o) {
    final armadaLabel = o.assignedArmada != null
        ? '${o.assignedArmada} (${o.assignedPlate ?? "-"})'
        : null;
    final loc = o.status == 'Kendala' && o.issueNote != null
        ? 'Kendala: ${o.issueNote}'
        : o.status == 'Selesai' && o.podRecipientName != null
            ? 'Diterima ${o.podRecipientName} (${o.podRecipientRole ?? "Penerima"})'
            : o.assignedDriverName != null
                ? 'Kurir: ${o.assignedDriverName} · ${o.customerAddress}'
                : o.customerAddress;

    return AdminOrder(
      no: o.orderNumber,
      customer: o.customerName,
      customerDesc: '${o.shippingMethod} · ${o.customerAddress}',
      items: o.itemsSummary,
      total: o.total,
      status: o.status,
      location: loc,
      timeLabel:
          '${o.createdAt.hour.toString().padLeft(2, '0')}:${o.createdAt.minute.toString().padLeft(2, '0')} WIB',
      phone: o.customerPhone.isNotEmpty ? o.customerPhone : '-',
      armada: armadaLabel,
      payment: o.paymentMethod,
    );
  }

  AdminOrder? findOrder(String no) {
    try {
      return orders.firstWhere((o) => o.no == no);
    } catch (_) {
      return null;
    }
  }

  double get omzetTotal => orders
      .where((o) => o.status != 'Batal')
      .fold(0.0, (sum, o) => sum + o.total);

  int get transaksiCount => orders.where((o) => o.status != 'Batal').length;

  void addOrder({
    required String customer,
    required String items,
    required double total,
    String payment = 'Tunai',
  }) {
    final no = 'HORD-$_nextOrderNo';
    _nextOrderNo++;
    final now = DateTime.now();
    _orders.insert(
      0,
      AdminOrder(
        no: no,
        customer: customer,
        customerDesc: 'Transaksi Kasir POS',
        items: items,
        total: total,
        status: 'Menunggu',
        location: 'Menunggu konfirmasi pembayaran',
        timeLabel: 'Baru saja',
        phone: '-',
        payment: payment,
      ),
    );
    SharedOrderStore.instance.createOrder(
      SharedOrder(
        id: no,
        orderNumber: no,
        doNumber: '#DO-$no',
        sjNumber: 'SJ-$no',
        customerName: customer,
        customerPhone: '-',
        customerAddress: 'Transaksi Kasir POS Depo',
        items: [
          SharedOrderItem(
            productId: no,
            name: items,
            quantity: 1,
            unit: 'paket',
            price: total,
            subtotal: total,
          ),
        ],
        subtotal: total,
        total: total,
        paymentMethod: payment,
        shippingMethod: 'Ambil / Kurir Toko',
        status: 'Menunggu',
        createdAt: now,
        updatedAt: now,
      ),
    );
    _audit('Transaksi POS baru $no · $customer · Rp ${total.toInt()}');
    notifyListeners();
  }

  void updateOrderStatus(String no, String status) {
    final i = _orders.indexWhere((o) => o.no == no);
    if (i >= 0) {
      final o = _orders[i];
      _orders[i] = o.copyWith(status: status);
      if ((status == 'Selesai' || status == 'Batal') && o.armada != null) {
        _setArmadaBusy(o.armada!, 'Standby');
      }
    }
    SharedOrderStore.instance.updateStatus(no, status);
    _audit('Status pesanan $no → $status');
    notifyListeners();
  }

  void assignArmada(String orderNo, String armadaLabel) {
    final i = _orders.indexWhere((o) => o.no == orderNo);
    if (i >= 0) {
      final o = _orders[i];
      _orders[i] = o.copyWith(status: 'Siap Muat', armada: armadaLabel);
    }
    _setArmadaBusy(armadaLabel, 'Kirim');

    Armada? matched;
    for (final a in _armadas) {
      if (armadaLabel.contains(a.plate) || armadaLabel.contains(a.name)) {
        matched = a;
        break;
      }
    }

    SharedOrderStore.instance.assignCourier(
      orderNumber: orderNo,
      armadaName: matched?.name ?? armadaLabel,
      plateNumber: matched?.plate ?? '-',
      driverName: matched?.driver ?? 'Kurir Toko',
      driverPhone: matched?.phone ?? '-',
      driverId: matched?.plate,
    );
    if (matched != null) {
      SharedArmadaStore.instance.updateDriverStatus(
        SharedDriverStatus(
          driverId: matched.plate,
          name: matched.driver,
          phone: matched.phone,
          plateNumber: matched.plate,
          vehicle: matched.name,
          readyForDispatch: true,
          status: 'Kirim',
          activeDoNumber: orderNo,
          updatedAt: DateTime.now(),
        ),
      );
    }
    _audit('Pesanan $orderNo ditugaskan ke $armadaLabel (Siap Muat Kurir)');
    notifyListeners();
  }

  void assignCourierDriver({
    required String orderNo,
    required String driverName,
    required String driverPhone,
    required String vehicleName,
    required String plateNumber,
    String? driverId,
  }) {
    final armadaLabel = '$vehicleName ($plateNumber) · $driverName';
    final i = _orders.indexWhere((o) => o.no == orderNo);
    if (i >= 0) {
      final o = _orders[i];
      _orders[i] = o.copyWith(status: 'Siap Muat', armada: armadaLabel);
    }
    _setArmadaBusy(plateNumber, 'Kirim');

    SharedOrderStore.instance.assignCourier(
      orderNumber: orderNo,
      armadaName: vehicleName,
      plateNumber: plateNumber,
      driverName: driverName,
      driverPhone: driverPhone,
      driverId: driverId ?? plateNumber,
    );

    SharedArmadaStore.instance.updateDriverStatus(
      SharedDriverStatus(
        driverId: driverId ?? plateNumber,
        name: driverName,
        phone: driverPhone,
        plateNumber: plateNumber,
        vehicle: vehicleName,
        readyForDispatch: true,
        status: 'Kirim',
        activeDoNumber: orderNo,
        updatedAt: DateTime.now(),
      ),
    );

    _audit('Pesanan $orderNo ditugaskan ke kurir $driverName ($plateNumber)');
    notifyListeners();
  }

  void _setArmadaBusy(String armadaName, String status) {
    for (final a in _armadas) {
      if (armadaName.contains(a.plate) || armadaName.contains(a.name)) {
        a.status = status;
      }
    }
  }

  // ── Armada ──────────────────────────────────────────────────────────────
  final List<Armada> _armadas = [
    Armada(
      name: 'Truk Canter',
      plate: 'B 9102 UY',
      driver: 'Pak Wardi',
      phone: '0812-9876-0001',
    ),
    Armada(
      name: 'GranMax Pick-up',
      plate: 'B 6161 TAB',
      driver: 'Pak Joko',
      phone: '0812-9876-0002',
    ),
    Armada(
      name: 'Tossa Viar',
      plate: 'B 6413 GH',
      driver: 'Pak Amin',
      phone: '0812-9876-0003',
    ),
    Armada(
      name: 'Tossa 02',
      plate: 'B 6414 GH',
      driver: 'Pak Rudi',
      phone: '0812-9876-0004',
    ),
  ];

  List<Armada> get armadas => List.unmodifiable(_armadas);

  void callDriver(String plateOrName) {
    _audit('Panggilan driver dilakukan: $plateOrName');
    notifyListeners();
  }

  // ── Notifikasi ──────────────────────────────────────────────────────────
  final List<StoreNotification> _notifications = [
    StoreNotification(
      title: 'Stok besi beton 10mm kritis',
      body: 'Sisa 9 btg di bawah buffer 25 btg. Segera buat PO ke supplier.',
      time: '5 menit lalu',
    ),
    StoreNotification(
      title: 'Pembayaran QRIS HORD-8817 diterima',
      body: 'Menunggu konfirmasi kasir untuk melanjutkan pengiriman.',
      time: '20 menit lalu',
    ),
    StoreNotification(
      title: 'Rit pasir Merapi tiba di depo',
      body: 'Stok pasir cor bertambah 7 m³. Sudah diverifikasi gudang.',
      time: '1 jam lalu',
      unread: false,
    ),
  ];

  List<StoreNotification> get notifications =>
      List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => n.unread).length;

  void markAllNotificationsRead() {
    for (final n in _notifications) {
      n.unread = false;
    }
    notifyListeners();
  }

  void addNotification(String title, String body) {
    _notifications.insert(
      0,
      StoreNotification(title: title, body: body, time: 'Baru saja'),
    );
    notifyListeners();
  }

  // ── Audit log ───────────────────────────────────────────────────────────
  final List<AuditEntry> _auditLog = [
    AuditEntry('08:12', 'Sesi kasir dibuka (shift pagi)'),
    AuditEntry('08:45', 'Stok masuk 100 sak semen dari PT Solusi Bangun'),
  ];

  List<AuditEntry> get auditLog => List.unmodifiable(_auditLog.reversed);

  void _audit(String message) {
    final now = TimeOfDay.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _auditLog.insert(0, AuditEntry(time, message));
    addNotification('Aktivitas operasional', message);
  }

  // ── PO / Pembelian ──────────────────────────────────────────────────────
  final List<PurchaseOrder> _purchaseOrders = [];

  List<PurchaseOrder> get purchaseOrders => List.unmodifiable(_purchaseOrders);

  void createPurchaseOrder({
    required String sku,
    required int qty,
    required String supplier,
  }) {
    final p = findBySku(sku);
    final name = p?.name ?? sku;
    final id = 'PO-${DateTime.now().millisecondsSinceEpoch % 100000}';
    _purchaseOrders.insert(
      0,
      PurchaseOrder(id: id, productName: name, qty: qty, supplier: supplier),
    );
    _audit('PO $id dibuat: $qty unit $name ke $supplier');
    notifyListeners();
  }

  void receivePurchaseOrder(String id) {
    final po = _purchaseOrders.firstWhere((p) => p.id == id);
    po.status = 'Diterima';
    final p = _products.firstWhere((x) => x.name == po.productName);
    final i = _products.indexOf(p);
    _products[i] = p.copyWith(stok: p.stok + po.qty);
    _audit('PO $id diterima · stok ${po.productName} bertambah ${po.qty}');
    notifyListeners();
  }

  // ── Bon (hutang) & pengeluaran ──────────────────────────────────────────
  final List<BonEntry> _bons = [
    BonEntry('Mandor Hendro', 5250000, 'Bon proyek ruko Fatmawati', '20 Des'),
  ];

  List<BonEntry> get bons => List.unmodifiable(_bons);
  double get bonTotal => _bons.fold(0.0, (s, b) => s + b.amount);

  void addBon(String customer, double amount, String note, String dueDate) {
    _bons.insert(0, BonEntry(customer, amount, note, dueDate));
    _audit(
      'Bon dicatat: $customer Rp ${amount.toInt()} (jatuh tempo $dueDate)',
    );
    notifyListeners();
  }

  final List<ExpenseEntry> _expenses = [
    ExpenseEntry('BBM Armada', 350000, 'Isi 3 unit armada operasional'),
    ExpenseEntry('Kuli Muat', 150000, 'Bongkar rit pasir pagi'),
  ];

  List<ExpenseEntry> get expenses => List.unmodifiable(_expenses);
  double get expenseTotal => _expenses.fold(0.0, (s, e) => s + e.amount);

  void addExpense(String category, double amount, String note) {
    _expenses.insert(0, ExpenseEntry(category, amount, note));
    _audit('Pengeluaran dicatat: $category Rp ${amount.toInt()}');
    notifyListeners();
  }

  // ── Profil & setelan toko ───────────────────────────────────────────────
  String storeName = 'Bangunan Tunas Harapan';
  String storeOwner = 'Bpk. Suryanto';
  String storeWhatsapp = '+62 812-3456-7890';
  bool storeOpen = true;
  String jamBuka = '07:00';
  String jamTutup = '17:00';
  bool bukaSetiapHari = true; // true: Senin–Sabtu; false: tiap hari
  int geofenceRadiusKm = 5;
  bool qrisActive = true;
  bool codActive = true;
  String pinOtorisasi = '';

  final List<Rekening> _rekenings = [
    Rekening(
      bank: 'BCA',
      noRek: '5123-456-789',
      atasNama: 'TB Sinar Abadi',
      active: true,
    ),
    Rekening(
      bank: 'MBR',
      noRek: '137-99-18789843-2',
      atasNama: 'TB Sinar',
      active: false,
    ),
  ];

  List<Rekening> get rekenings => List.unmodifiable(_rekenings);

  final List<StaffMember> _staff = [
    StaffMember('Bpk. Suryanto', 'Pemilik', '0812-1000-0001'),
    StaffMember('Rina', 'Kasir', '0812-1000-0002'),
    StaffMember('Agus', 'Kasir', '0812-1000-0003'),
    StaffMember('Wardi', 'Logistik', '0812-1000-0004'),
  ];

  List<StaffMember> get staff => List.unmodifiable(_staff);

  void updateStoreProfile({String? name, String? owner, String? whatsapp}) {
    if (name != null && name.trim().isNotEmpty) storeName = name.trim();
    if (owner != null && owner.trim().isNotEmpty) storeOwner = owner.trim();
    if (whatsapp != null &&
        whatsapp.trim().replaceAll(RegExp(r'[^0-9+]'), '').isNotEmpty) {
      storeWhatsapp = whatsapp.trim();
    }
    _audit('Profil toko diperbarui');
    notifyListeners();
  }

  void setStoreOpen(bool open) {
    storeOpen = open;
    _audit(
      open
          ? 'Toko dibuka · menerima pesanan'
          : 'Toko ditutup sementara · pesanan ditahan',
    );
    notifyListeners();
  }

  void setJamOperasional(String buka, String tutup, bool setiapHari) {
    jamBuka = buka;
    jamTutup = tutup;
    bukaSetiapHari = setiapHari;
    _audit('Jam operasional depo diubah menjadi $buka – $tutup WIB');
    notifyListeners();
  }

  void setGeofenceRadius(int km) {
    geofenceRadiusKm = km;
    _audit('Radius geofence armada diatur menjadi $km km');
    notifyListeners();
  }

  void toggleQris(bool v) {
    qrisActive = v;
    _audit('Pembayaran QRIS ${v ? 'diaktifkan' : 'dinonaktifkan'}');
    notifyListeners();
  }

  void toggleCod(bool v) {
    codActive = v;
    _audit('Pembayaran COD ${v ? 'diaktifkan' : 'dinonaktifkan'}');
    notifyListeners();
  }

  void addRekening(String bank, String noRek, String atasNama) {
    _rekenings.add(
      Rekening(bank: bank.toUpperCase(), noRek: noRek, atasNama: atasNama),
    );
    _audit('Rekening $bank ditambahkan ($noRek)');
    notifyListeners();
  }

  void addStaff(String name, String role) {
    _staff.add(StaffMember(name, role, '-'));
    _audit('Staf baru ditambahkan: $name ($role)');
    notifyListeners();
  }

  void setPinOtorisasi(String pin) {
    pinOtorisasi = pin;
    _audit('PIN otorisasi kasir diperbarui');
    notifyListeners();
  }

  void recordSuratJalan(String no) {
    _audit('Surat jalan pesanan $no dibuat');
    notifyListeners();
  }

  void saveStoreSettings() {
    _audit('Setelan toko disimpan');
    notifyListeners();
  }
}
