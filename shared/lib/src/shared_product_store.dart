import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'shared_product.dart';

/// Singleton store yang di-share antara admin & user.
/// Admin menulis -> Firestore `shared_products` -> User membaca real-time via ChangeNotifier.
class SharedProductStore extends ChangeNotifier {
  SharedProductStore._();
  static final SharedProductStore instance = SharedProductStore._();

  final List<SharedProduct> _products = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  bool get isInitialized => _subscription != null;

  Future<void> initialize() async {
    if (_subscription != null) return;
    try {
      _subscription = FirebaseFirestore.instance
          .collection('shared_products')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          _products
            ..clear()
            ..addAll(snapshot.docs.map(SharedProduct.fromFirestore));
          notifyListeners();
        },
        onError: (e) {
          debugPrint('SharedProductStore stream error: $e');
          _subscription = null;
        },
      );
    } catch (e) {
      debugPrint('SharedProductStore initialize error: $e');
      _subscription = null;
    }
  }

  Future<void> disposeSync() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  List<SharedProduct> get products => List.unmodifiable(_products);

  /// Produk yang aktif dan bisa dilihat user (onlineOn = true).
  List<SharedProduct> get userVisibleProducts =>
      _products.where((p) => p.onlineOn).toList();

  /// Tambah produk baru dari admin dan sinkronkan ke Firestore.
  Future<void> addProduct(SharedProduct product) async {
    await initialize();

    var published = product;
    if (published.photoBytes.isNotEmpty) {
      try {
        final ref = FirebaseStorage.instance
            .ref()
            .child('shared_products')
            .child('${published.sku}.jpg');
        await ref
            .putData(
              published.photoBytes.first,
              SettableMetadata(contentType: 'image/jpeg'),
            )
            .timeout(const Duration(seconds: 15));
        final url = await ref.getDownloadURL();
        published = published.copyWith(imageUrl: url);
      } catch (e) {
        // Jika upload Storage gagal (mis. CORS/rules/offline), tetap lanjut
        // menyimpan metadata produk ke Firestore agar tampil di app user.
        debugPrint('Upload foto produk gagal, lanjut simpan ke Firestore: $e');
      }
    }

    // Update list lokal langsung supaya responsif
    final idx = _products.indexWhere((p) => p.sku == published.sku);
    if (idx >= 0) {
      _products[idx] = published;
    } else {
      _products.insert(0, published);
    }
    notifyListeners();

    await FirebaseFirestore.instance
        .collection('shared_products')
        .doc(published.sku)
        .set(published.toFirestore(), SetOptions(merge: true));
  }

  /// Update stok (dipanggil saat ada transaksi / penyesuaian admin).
  Future<void> updateStock(String sku, int delta) async {
    final i = _products.indexWhere((p) => p.sku == sku);
    if (i < 0) return;
    final newStock = (_products[i].stock + delta).clamp(0, 999999);
    _products[i].stock = newStock;
    notifyListeners();

    try {
      await FirebaseFirestore.instance
          .collection('shared_products')
          .doc(sku)
          .update({'stock': newStock});
    } catch (_) {}
  }

  /// Hapus / nonaktifkan produk.
  Future<void> removeProduct(String sku) async {
    _products.removeWhere((p) => p.sku == sku);
    notifyListeners();

    try {
      await FirebaseFirestore.instance
          .collection('shared_products')
          .doc(sku)
          .delete();
    } catch (_) {}
  }

  bool skuExists(String sku) => _products.any((p) => p.sku == sku);

  int get count => _products.length;
}
