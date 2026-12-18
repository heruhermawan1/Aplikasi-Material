import 'product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;
  bool isSelected;
  String? note;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.isSelected = true,
    this.note,
  });

  double get subtotal => product.finalPrice * quantity;
}

class VoucherModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String type; // discount, freeShipping, cashback
  final double value;
  final double minTransaction;
  final double? maxDiscount;
  final DateTime expiredAt;
  final bool isUsed;

  VoucherModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    required this.minTransaction,
    this.maxDiscount,
    required this.expiredAt,
    this.isUsed = false,
  });
}
