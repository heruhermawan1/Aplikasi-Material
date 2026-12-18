class OrderModel {
  final String id;
  final String orderNumber;
  final DateTime createdAt;
  final String status;
  final List<OrderItem> items;
  final double subtotal;
  final double discount;
  final double shippingCost;
  final double serviceFee;
  final double total;
  final String paymentMethod;
  final String shippingMethod;
  final AddressModel address;
  final String? trackingNumber;
  final String? courierName;
  final String? courierPhone;
  final DateTime? estimatedDelivery;
  final List<TrackingStep> trackingSteps;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.createdAt,
    required this.status,
    required this.items,
    required this.subtotal,
    this.discount = 0,
    this.shippingCost = 0,
    this.serviceFee = 0,
    required this.total,
    required this.paymentMethod,
    required this.shippingMethod,
    required this.address,
    this.trackingNumber,
    this.courierName,
    this.courierPhone,
    this.estimatedDelivery,
    this.trackingSteps = const [],
  });
}

class OrderItem {
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final String unit;
  final double subtotal;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.subtotal,
  });
}

class AddressModel {
  final String id;
  final String name;
  final String phone;
  final String address;
  final String district;
  final String city;
  final String province;
  final String postalCode;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.district,
    required this.city,
    required this.province,
    required this.postalCode,
    this.isDefault = false,
  });
}

class TrackingStep {
  final String title;
  final String description;
  final DateTime? time;
  final bool isCompleted;
  final bool isActive;

  TrackingStep({
    required this.title,
    required this.description,
    this.time,
    this.isCompleted = false,
    this.isActive = false,
  });
}
