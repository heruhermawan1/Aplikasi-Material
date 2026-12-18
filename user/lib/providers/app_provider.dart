import 'dart:typed_data';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:matrial_shared/matrial_shared.dart';
import '../models/product_model.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import 'mock_data.dart';

class AppProvider extends ChangeNotifier {
  // Theme
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // Auth
  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;
  String _userName = 'Heru';
  String get userName => _userName;
  String _userRole = 'customer'; // customer | staff
  String get userRole => _userRole;
  String _userEmail = '';
  String get userEmail => _userEmail;
  String _userPhone = '0812-3456-789';
  String get userPhone => _userPhone;
  String _userAddress = 'Jl. Merdeka No. 45, Malang, Jawa Timur';
  String get userAddress => _userAddress;
  Uint8List? _userPhotoBytes; // bytes foto profil (web & mobile)
  Uint8List? get userPhotoBytes => _userPhotoBytes;

  void updatePhotoBytes(Uint8List? bytes) {
    _userPhotoBytes = bytes;
    notifyListeners();
  }

  void login({
    String name = 'Heru',
    String role = 'customer',
    String? email,
    String? phone,
    String? address,
  }) {
    _isLoggedIn = true;
    if (name.trim().isNotEmpty) _userName = name.trim();
    _userRole = role;
    if (email != null && email.trim().isNotEmpty) _userEmail = email.trim();
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (address != null && address.trim().isNotEmpty) {
      _userAddress = address.trim();
    }
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    if (name != null && name.trim().isNotEmpty) _userName = name.trim();
    if (email != null && email.trim().isNotEmpty) _userEmail = email.trim();
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (address != null && address.trim().isNotEmpty) {
      _userAddress = address.trim();
    }
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _userName = 'Heru';
    _userRole = 'customer';
    _userEmail = '';
    _userPhone = '0812-3456-789';
    _userAddress = 'Jl. Merdeka No. 45, Malang, Jawa Timur';
    _userPhotoBytes = null;
    notifyListeners();
  }

  // Cart
  final List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => _cartItems;
  int get cartCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  void addToCart(ProductModel product, {int quantity = 1}) {
    final index = _cartItems.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _cartItems[index].quantity += quantity;
    } else {
      _cartItems.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    _cartItems.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  void updateCartQuantity(String productId, int quantity) {
    final index = _cartItems.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
    }
    notifyListeners();
  }

  void toggleCartItemSelected(String productId) {
    final index = _cartItems.indexWhere((i) => i.product.id == productId);
    if (index >= 0) {
      _cartItems[index].isSelected = !_cartItems[index].isSelected;
    }
    notifyListeners();
  }

  void selectAllCart(bool value) {
    for (final item in _cartItems) {
      item.isSelected = value;
    }
    notifyListeners();
  }

  void removeSelectedCartItems() {
    _cartItems.removeWhere((i) => i.isSelected);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  double get cartSubtotal => _cartItems
      .where((i) => i.isSelected)
      .fold(0, (sum, item) => sum + item.subtotal);

  // Wishlist
  final List<ProductModel> _wishlist = [];
  List<ProductModel> get wishlist => _wishlist;

  void toggleWishlist(ProductModel product) {
    final index = _wishlist.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _wishlist.removeAt(index);
    } else {
      _wishlist.add(product);
    }
    notifyListeners();
  }

  bool isWishlisted(String productId) =>
      _wishlist.any((p) => p.id == productId);

  // Notifications
  int _unreadNotifications = 3;
  int get unreadNotifications => _unreadNotifications;

  void clearNotifications() {
    _unreadNotifications = 0;
    notifyListeners();
  }

  // ── Produk dari admin (SharedProductStore) ──────────────────────────────
  /// Konversi SharedProduct → ProductModel agar kompatibel dengan UI user.
  static ProductModel _toProductModel(SharedProduct p) {
    return ProductModel(
      id: p.id,
      name: p.name,
      brand: p.brand,
      category: p.category,
      subCategory: p.subCategory,
      description: p.description,
      imageUrl: p.imageUrl ?? '',
      price: p.price,
      discountPrice: p.discountPrice,
      discountPercent: p.discountPercent,
      unit: p.unit,
      stock: p.stock,
      minOrder: p.minOrder,
      rating: 0,
      reviewCount: 0,
      weight: p.bobot ?? 0,
      specifications: '',
      isBestseller: false,
      isPromo: p.promoLabel != null,
      photoBytes: p.photoBytes,
      wholesalePrices: p.hargaGrosir != null
          ? [
              WholesalePrice(
                minQty: p.minGrosir ?? 1,
                price: p.hargaGrosir!,
                label: p.grosirLabel ?? 'Grosir',
              ),
            ]
          : [],
    );
  }

  /// Produk baru dari admin yang belum ada di MockData.
  List<ProductModel> get newProducts => SharedProductStore
      .instance
      .userVisibleProducts
      .map(_toProductModel)
      .toList();

  /// Semua produk: MockData + produk baru dari admin.
  List<ProductModel> get allProducts => [...newProducts, ...MockData.products];

  /// Filter per kategori user (string category dari MockData).
  List<ProductModel> productsForCategory(String category) {
    return allProducts.where((p) => p.category == category).toList();
  }

  /// Filter per subkategori.
  List<ProductModel> productsForSubCategory(String subCat) {
    return allProducts.where((p) => p.subCategory == subCat).toList();
  }

  // ── Pesanan Terpadu (SharedOrderStore) ─────────────────────────────────
  List<OrderModel> get orders {
    final synced = SharedOrderStore.instance.orders.map(_toOrderModel).toList();
    final syncedNos = synced.map((o) => o.orderNumber).toSet();
    final mockOnly =
        MockData.sampleOrders.where((o) => !syncedNos.contains(o.orderNumber));
    return [...synced, ...mockOnly];
  }

  static OrderModel _toOrderModel(SharedOrder o) {
    final displayStatus = switch (o.status) {
      'Menunggu' => 'Menunggu Pembayaran',
      'Siap Muat' => 'Dikemas',
      'Dalam Rute' => 'Dikirim',
      'Batal' => 'Dibatalkan',
      _ => o.status,
    };

    return OrderModel(
      id: o.id,
      orderNumber: o.orderNumber,
      createdAt: o.createdAt,
      status: displayStatus,
      items: o.items
          .map(
            (i) => OrderItem(
              productId: i.productId,
              productName: i.name,
              productImage: i.imageUrl ?? '',
              price: i.price,
              quantity: i.quantity,
              unit: i.unit,
              subtotal: i.subtotal,
            ),
          )
          .toList(),
      subtotal: o.subtotal,
      shippingCost: o.shippingCost,
      serviceFee: o.serviceFee,
      total: o.total,
      paymentMethod: o.paymentMethod,
      shippingMethod: o.shippingMethod,
      address: AddressModel(
        id: 'addr-${o.id}',
        name: o.customerName,
        phone: o.customerPhone,
        address: o.customerAddress,
        district: '-',
        city: '-',
        province: '-',
        postalCode: '-',
        isDefault: true,
      ),
      trackingNumber: o.doNumber.isNotEmpty ? o.doNumber : o.sjNumber,
      courierName: o.assignedDriverName != null
          ? '${o.assignedDriverName} (${o.assignedPlate ?? o.assignedArmada ?? "Armada"})'
          : null,
      courierPhone: o.assignedDriverPhone,
      estimatedDelivery: o.updatedAt.add(const Duration(hours: 2)),
      trackingSteps: o.timeline
          .map(
            (s) => TrackingStep(
              title: s.title,
              description: s.subtitle,
              time: o.updatedAt,
              isCompleted: s.isCompleted,
              isActive: s.isCurrent,
            ),
          )
          .toList(),
    );
  }

  Future<SharedOrder> placeSharedOrder({
    required List<CartItem> items,
    required double subtotal,
    required double shippingCost,
    required double total,
    required String paymentMethod,
    required String shippingMethod,
    required String address,
  }) async {
    final now = DateTime.now();
    final suffix = (now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    final orderNo = 'ORD-$suffix';
    final doNo = '#DO-$suffix';
    final sjNo = 'SJ-$suffix';

    final order = SharedOrder(
      id: orderNo,
      orderNumber: orderNo,
      doNumber: doNo,
      sjNumber: sjNo,
      customerName: _userName,
      customerPhone: _userPhone,
      customerAddress: address,
      items: items
          .map(
            (i) => SharedOrderItem(
              productId: i.product.id,
              name: i.product.name,
              category: i.product.category,
              quantity: i.quantity,
              unit: i.product.unit,
              price: i.product.finalPrice,
              subtotal: i.subtotal,
              weightKg: i.product.weight > 0 ? i.product.weight : 1.0,
              imageUrl: i.product.imageUrl,
            ),
          )
          .toList(),
      subtotal: subtotal,
      shippingCost: shippingCost,
      serviceFee: 2000,
      total: total,
      paymentMethod: paymentMethod,
      shippingMethod: shippingMethod,
      status: 'Menunggu',
      createdAt: now,
      updatedAt: now,
    );

    return SharedOrderStore.instance.createOrder(order);
  }

  Future<void> confirmOrderReceived(String orderNumber) async {
    await SharedOrderStore.instance.updateStatus(
      orderNumber,
      'Selesai',
      note: 'Diterima & dikonfirmasi oleh pelanggan ($_userName)',
    );
  }

  void listenToSharedStore() {
    SharedProductStore.instance.addListener(_onSharedStoreChanged);
    SharedOrderStore.instance.addListener(_onSharedStoreChanged);
    if (Firebase.apps.isNotEmpty) {
      SharedProductStore.instance.initialize();
      SharedOrderStore.instance.initialize();
    }
  }

  void _onSharedStoreChanged() => notifyListeners();

  @override
  void dispose() {
    SharedProductStore.instance.removeListener(_onSharedStoreChanged);
    SharedOrderStore.instance.removeListener(_onSharedStoreChanged);
    super.dispose();
  }
}
