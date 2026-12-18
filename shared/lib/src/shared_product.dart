import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Produk yang dibuat admin dan langsung terlihat di app user.
class SharedProduct {
  final String id;
  final String name;
  final String brand;
  final String category;      // kategori user: 'Material Dasar', 'Struktur', dll
  final String subCategory;
  final String description;
  final double price;
  final double? discountPrice;
  final double discountPercent;
  final String unit;
  int stock;
  final int minOrder;
  final double? hargaGrosir;
  final int? minGrosir;
  final String? grosirLabel;
  final int? minBuffer;
  final String gudang;
  final String sku;
  final double? hargaPokok;
  final String? promoLabel;
  final String? deskripsi;
  final double? bobot;

  /// Foto yang di-upload oleh admin (bytes, bekerja di web & mobile).
  final List<Uint8List> photoBytes;

  /// Path asset fallback jika photoBytes kosong.
  final String? imageUrl;

  final bool kasirOn;
  final bool onlineOn;
  final DateTime createdAt;

  SharedProduct({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.price,
    this.discountPrice,
    this.discountPercent = 0,
    required this.unit,
    required this.stock,
    this.minOrder = 1,
    this.hargaGrosir,
    this.minGrosir,
    this.grosirLabel,
    this.minBuffer,
    required this.gudang,
    required this.sku,
    this.hargaPokok,
    this.promoLabel,
    this.deskripsi,
    this.bobot,
    this.photoBytes = const [],
    this.imageUrl,
    this.kasirOn = true,
    this.onlineOn = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Gambar utama (bytes jika ada, fallback ke imageUrl).
  bool get hasPhoto => photoBytes.isNotEmpty;

  double get finalPrice => discountPrice ?? price;
  bool get hasDiscount =>
      discountPrice != null && discountPrice! < price;

  SharedProduct copyWith({
    String? imageUrl,
  }) {
    return SharedProduct(
      id: id,
      name: name,
      brand: brand,
      category: category,
      subCategory: subCategory,
      description: description,
      price: price,
      discountPrice: discountPrice,
      discountPercent: discountPercent,
      unit: unit,
      stock: stock,
      minOrder: minOrder,
      hargaGrosir: hargaGrosir,
      minGrosir: minGrosir,
      grosirLabel: grosirLabel,
      minBuffer: minBuffer,
      gudang: gudang,
      sku: sku,
      hargaPokok: hargaPokok,
      promoLabel: promoLabel,
      deskripsi: deskripsi,
      bobot: bobot,
      photoBytes: photoBytes,
      imageUrl: imageUrl ?? this.imageUrl,
      kasirOn: kasirOn,
      onlineOn: onlineOn,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    String? photoBase64;
    if ((imageUrl == null || imageUrl!.isEmpty) &&
        photoBytes.isNotEmpty &&
        photoBytes.first.lengthInBytes <= 700 * 1024) {
      photoBase64 = base64Encode(photoBytes.first);
    }
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'category': category,
      'subCategory': subCategory,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'discountPercent': discountPercent,
      'unit': unit,
      'stock': stock,
      'minOrder': minOrder,
      'hargaGrosir': hargaGrosir,
      'minGrosir': minGrosir,
      'grosirLabel': grosirLabel,
      'minBuffer': minBuffer,
      'gudang': gudang,
      'sku': sku,
      'hargaPokok': hargaPokok,
      'promoLabel': promoLabel,
      'deskripsi': deskripsi,
      'bobot': bobot,
      'imageUrl': imageUrl,
      'photoBase64': photoBase64,
      'kasirOn': kasirOn,
      'onlineOn': onlineOn,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SharedProduct.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final createdAt = data['createdAt'];
    final rawBase64 = data['photoBase64']?.toString();
    List<Uint8List> decodedPhotos = const [];
    if (rawBase64 != null && rawBase64.isNotEmpty) {
      try {
        decodedPhotos = [base64Decode(rawBase64)];
      } catch (_) {}
    }
    return SharedProduct(
      id: (data['id'] ?? doc.id).toString(),
      name: (data['name'] ?? '').toString(),
      brand: (data['brand'] ?? '').toString(),
      category: (data['category'] ?? 'Material Dasar').toString(),
      subCategory: (data['subCategory'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      price: (data['price'] as num?)?.toDouble() ?? 0,
      discountPrice: (data['discountPrice'] as num?)?.toDouble(),
      discountPercent: (data['discountPercent'] as num?)?.toDouble() ?? 0,
      unit: (data['unit'] ?? 'pcs').toString(),
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      minOrder: (data['minOrder'] as num?)?.toInt() ?? 1,
      hargaGrosir: (data['hargaGrosir'] as num?)?.toDouble(),
      minGrosir: (data['minGrosir'] as num?)?.toInt(),
      grosirLabel: data['grosirLabel']?.toString(),
      minBuffer: (data['minBuffer'] as num?)?.toInt(),
      gudang: (data['gudang'] ?? '').toString(),
      sku: (data['sku'] ?? '').toString(),
      hargaPokok: (data['hargaPokok'] as num?)?.toDouble(),
      promoLabel: data['promoLabel']?.toString(),
      deskripsi: data['deskripsi']?.toString(),
      bobot: (data['bobot'] as num?)?.toDouble(),
      photoBytes: decodedPhotos,
      imageUrl: data['imageUrl']?.toString(),
      kasirOn: data['kasirOn'] as bool? ?? true,
      onlineOn: data['onlineOn'] as bool? ?? true,
      createdAt: createdAt is Timestamp
          ? createdAt.toDate()
          : DateTime.now(),
    );
  }
}
