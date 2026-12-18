import 'dart:typed_data';

// Model produk material untuk katalog depo.
class Product {
  final String name;
  final String sku;
  final String gudang;
  final String unit; // sak | btg | m³ | pcs | pail | dus | m | kg | galon
  final double harga;
  final double? hargaPokok;
  final double? hargaGrosir;
  final int? minGrosir;
  final String? grosirLabel;
  final int stok;
  final int? minBuffer;
  final String kategori;
  final String? promoLabel;
  final String? orderSatuan;
  final double? hargaRit;
  final bool isRit;
  final bool active;
  final bool draft;
  final String? deskripsi;
  final String? imageUrl;

  /// Foto yang di-upload langsung oleh admin (web & mobile).
  final List<Uint8List> imageBytes;

  const Product({
    required this.name,
    required this.sku,
    required this.gudang,
    required this.unit,
    required this.harga,
    this.hargaPokok,
    this.hargaGrosir,
    this.minGrosir,
    this.grosirLabel,
    required this.stok,
    this.minBuffer,
    required this.kategori,
    this.promoLabel,
    this.orderSatuan,
    this.hargaRit,
    this.isRit = false,
    this.active = true,
    this.draft = false,
    this.deskripsi,
    this.imageUrl,
    List<Uint8List>? imageBytes,
  }) : imageBytes = imageBytes ?? const [];

  bool get isKritis => minBuffer != null && stok < minBuffer!;
  int get defisit => isKritis ? (minBuffer! - stok) : 0;

  Product copyWith({
    String? name,
    String? sku,
    String? gudang,
    String? unit,
    double? harga,
    double? hargaPokok,
    double? hargaGrosir,
    int? minGrosir,
    String? grosirLabel,
    int? stok,
    int? minBuffer,
    String? kategori,
    String? promoLabel,
    String? orderSatuan,
    double? hargaRit,
    bool? isRit,
    bool? active,
    bool? draft,
    String? deskripsi,
    String? imageUrl,
    List<Uint8List>? imageBytes,
  }) {
    return Product(
      name: name ?? this.name,
      sku: sku ?? this.sku,
      gudang: gudang ?? this.gudang,
      unit: unit ?? this.unit,
      harga: harga ?? this.harga,
      hargaPokok: hargaPokok ?? this.hargaPokok,
      hargaGrosir: hargaGrosir ?? this.hargaGrosir,
      minGrosir: minGrosir ?? this.minGrosir,
      grosirLabel: grosirLabel ?? this.grosirLabel,
      stok: stok ?? this.stok,
      minBuffer: minBuffer ?? this.minBuffer,
      kategori: kategori ?? this.kategori,
      promoLabel: promoLabel ?? this.promoLabel,
      orderSatuan: orderSatuan ?? this.orderSatuan,
      hargaRit: hargaRit ?? this.hargaRit,
      isRit: isRit ?? this.isRit,
      active: active ?? this.active,
      draft: draft ?? this.draft,
      deskripsi: deskripsi ?? this.deskripsi,
      imageUrl: imageUrl ?? this.imageUrl,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}
