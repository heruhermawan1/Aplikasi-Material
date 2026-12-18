import 'dart:typed_data';

class ProductModel {
  final String id;
  final String name;
  final String brand;
  final String category;
  final String subCategory;
  final String description;
  final String imageUrl;
  final List<String> images;
  final double price;
  final double? discountPrice;
  final double discountPercent;
  final String unit;
  final int stock;
  final int minOrder;
  final double rating;
  final int reviewCount;
  final double weight;
  final String dimensions;
  final String specifications;
  final bool isFavorite;
  final bool isPromo;
  final bool isBestseller;
  final List<WholesalePrice> wholesalePrices;

  /// Foto yang diupload admin (bytes). Digunakan jika imageUrl kosong.
  final List<Uint8List> photoBytes;

  ProductModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.description,
    required this.imageUrl,
    this.images = const [],
    required this.price,
    this.discountPrice,
    this.discountPercent = 0,
    required this.unit,
    required this.stock,
    this.minOrder = 1,
    this.rating = 0,
    this.reviewCount = 0,
    this.weight = 0,
    this.dimensions = '',
    this.specifications = '',
    this.isFavorite = false,
    this.isPromo = false,
    this.isBestseller = false,
    this.wholesalePrices = const [],
    this.photoBytes = const [],
  });

  double get finalPrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  /// Gambar utama: bytes jika ada (produk dari admin), fallback ke imageUrl.
  bool get hasPhotoBytes => photoBytes.isNotEmpty;

  ProductModel copyWith({bool? isFavorite}) {
    return ProductModel(
      id: id,
      name: name,
      brand: brand,
      category: category,
      subCategory: subCategory,
      description: description,
      imageUrl: imageUrl,
      images: images,
      price: price,
      discountPrice: discountPrice,
      discountPercent: discountPercent,
      unit: unit,
      stock: stock,
      minOrder: minOrder,
      rating: rating,
      reviewCount: reviewCount,
      weight: weight,
      dimensions: dimensions,
      specifications: specifications,
      isFavorite: isFavorite ?? this.isFavorite,
      isPromo: isPromo,
      isBestseller: isBestseller,
      wholesalePrices: wholesalePrices,
      photoBytes: photoBytes,
    );
  }
}

class WholesalePrice {
  final int minQty;
  final int? maxQty;
  final double price;
  final String label;

  WholesalePrice({
    required this.minQty,
    this.maxQty,
    required this.price,
    required this.label,
  });
}
