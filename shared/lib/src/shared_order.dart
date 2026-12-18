import 'package:cloud_firestore/cloud_firestore.dart';

/// Item material dalam satu pesanan terpadu (User -> Admin -> Kurir).
class SharedOrderItem {
  final String productId;
  final String sku;
  final String name;
  final String category;
  final int quantity;
  final String unit;
  final double price;
  final double subtotal;
  final double weightKg;
  final String? imageUrl;

  const SharedOrderItem({
    required this.productId,
    this.sku = '',
    required this.name,
    this.category = 'Material Bangunan',
    required this.quantity,
    required this.unit,
    required this.price,
    required this.subtotal,
    this.weightKg = 1.0,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'sku': sku,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'price': price,
        'subtotal': subtotal,
        'weightKg': weightKg,
        'imageUrl': imageUrl,
      };

  factory SharedOrderItem.fromMap(Map<String, dynamic> map) {
    return SharedOrderItem(
      productId: (map['productId'] ?? '').toString(),
      sku: (map['sku'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? 'Material Bangunan').toString(),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unit: (map['unit'] ?? 'pcs').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toDouble() ?? 0,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 1.0,
      imageUrl: map['imageUrl']?.toString(),
    );
  }
}

/// Langkah timeline pengiriman yang dibaca User, Admin, dan Kurir.
class SharedOrderStep {
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isCompleted;
  final bool isCurrent;

  const SharedOrderStep({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    this.isCompleted = false,
    this.isCurrent = false,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'subtitle': subtitle,
        'timeLabel': timeLabel,
        'isCompleted': isCompleted,
        'isCurrent': isCurrent,
      };

  factory SharedOrderStep.fromMap(Map<String, dynamic> map) {
    return SharedOrderStep(
      title: (map['title'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      timeLabel: (map['timeLabel'] ?? '').toString(),
      isCompleted: map['isCompleted'] as bool? ?? false,
      isCurrent: map['isCurrent'] as bool? ?? false,
    );
  }
}

/// Pesanan terpadu yang menghubungkan User (pembeli), Admin (kasir/dispatch),
/// dan Kurir (pengantar).
///
/// Status standar:
/// - `Menunggu` : baru dibuat oleh User / POS, menunggu verifikasi pembayaran/admin
/// - `Diproses` : pembayaran/order diverifikasi Admin, sedang disiapkan gudang
/// - `Siap Muat`: sudah ditugaskan ke armada/kurir, siap dimuat oleh Kurir
/// - `Dalam Rute`: Kurir sudah verifikasi muat & sedang menuju lokasi proyek
/// - `Dikirim`  : alias dalam perjalanan
/// - `Selesai`  : POD diterima & dikonfirmasi
/// - `Kendala`  : ada laporan kendala dari Kurir
/// - `Batal`    : dibatalkan
class SharedOrder {
  final String id;
  final String orderNumber;
  final String doNumber;
  final String sjNumber;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String customerNote;
  final List<SharedOrderItem> items;
  final double subtotal;
  final double shippingCost;
  final double serviceFee;
  final double total;
  final String paymentMethod;
  final String shippingMethod;
  final String status;
  final String? assignedArmada;
  final String? assignedPlate;
  final String? assignedDriverId;
  final String? assignedDriverName;
  final String? assignedDriverPhone;
  final String? podRecipientName;
  final String? podRecipientRole;
  final String? podNote;
  final String? issueNote;
  final List<SharedOrderStep> timeline;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SharedOrder({
    required this.id,
    required this.orderNumber,
    required this.doNumber,
    required this.sjNumber,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    this.customerNote = '',
    required this.items,
    required this.subtotal,
    this.shippingCost = 0,
    this.serviceFee = 0,
    required this.total,
    required this.paymentMethod,
    required this.shippingMethod,
    required this.status,
    this.assignedArmada,
    this.assignedPlate,
    this.assignedDriverId,
    this.assignedDriverName,
    this.assignedDriverPhone,
    this.podRecipientName,
    this.podRecipientRole,
    this.podNote,
    this.issueNote,
    this.timeline = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  String get itemsSummary {
    if (items.isEmpty) return '-';
    return items.map((e) => '${e.quantity} ${e.unit} ${e.name}').join(', ');
  }

  SharedOrder copyWith({
    String? status,
    String? assignedArmada,
    String? assignedPlate,
    String? assignedDriverId,
    String? assignedDriverName,
    String? assignedDriverPhone,
    String? podRecipientName,
    String? podRecipientRole,
    String? podNote,
    String? issueNote,
    List<SharedOrderStep>? timeline,
    DateTime? updatedAt,
  }) {
    return SharedOrder(
      id: id,
      orderNumber: orderNumber,
      doNumber: doNumber,
      sjNumber: sjNumber,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAddress: customerAddress,
      customerNote: customerNote,
      items: items,
      subtotal: subtotal,
      shippingCost: shippingCost,
      serviceFee: serviceFee,
      total: total,
      paymentMethod: paymentMethod,
      shippingMethod: shippingMethod,
      status: status ?? this.status,
      assignedArmada: assignedArmada ?? this.assignedArmada,
      assignedPlate: assignedPlate ?? this.assignedPlate,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      assignedDriverName: assignedDriverName ?? this.assignedDriverName,
      assignedDriverPhone: assignedDriverPhone ?? this.assignedDriverPhone,
      podRecipientName: podRecipientName ?? this.podRecipientName,
      podRecipientRole: podRecipientRole ?? this.podRecipientRole,
      podNote: podNote ?? this.podNote,
      issueNote: issueNote ?? this.issueNote,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'orderNumber': orderNumber,
        'doNumber': doNumber,
        'sjNumber': sjNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'customerAddress': customerAddress,
        'customerNote': customerNote,
        'items': items.map((e) => e.toMap()).toList(),
        'subtotal': subtotal,
        'shippingCost': shippingCost,
        'serviceFee': serviceFee,
        'total': total,
        'paymentMethod': paymentMethod,
        'shippingMethod': shippingMethod,
        'status': status,
        'assignedArmada': assignedArmada,
        'assignedPlate': assignedPlate,
        'assignedDriverId': assignedDriverId,
        'assignedDriverName': assignedDriverName,
        'assignedDriverPhone': assignedDriverPhone,
        'podRecipientName': podRecipientName,
        'podRecipientRole': podRecipientRole,
        'podNote': podNote,
        'issueNote': issueNote,
        'timeline': timeline.map((e) => e.toMap()).toList(),
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory SharedOrder.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final rawItems = (data['items'] as List?) ?? [];
    final rawTimeline = (data['timeline'] as List?) ?? [];
    final created = data['createdAt'];
    final updated = data['updatedAt'];

    return SharedOrder(
      id: (data['id'] ?? doc.id).toString(),
      orderNumber: (data['orderNumber'] ?? doc.id).toString(),
      doNumber: (data['doNumber'] ?? '').toString(),
      sjNumber: (data['sjNumber'] ?? '').toString(),
      customerName: (data['customerName'] ?? '').toString(),
      customerPhone: (data['customerPhone'] ?? '').toString(),
      customerAddress: (data['customerAddress'] ?? '').toString(),
      customerNote: (data['customerNote'] ?? '').toString(),
      items: rawItems
          .whereType<Map>()
          .map((e) => SharedOrderItem.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
      shippingCost: (data['shippingCost'] as num?)?.toDouble() ?? 0,
      serviceFee: (data['serviceFee'] as num?)?.toDouble() ?? 0,
      total: (data['total'] as num?)?.toDouble() ?? 0,
      paymentMethod: (data['paymentMethod'] ?? 'Transfer').toString(),
      shippingMethod: (data['shippingMethod'] ?? 'Kurir Toko').toString(),
      status: (data['status'] ?? 'Menunggu').toString(),
      assignedArmada: data['assignedArmada']?.toString(),
      assignedPlate: data['assignedPlate']?.toString(),
      assignedDriverId: data['assignedDriverId']?.toString(),
      assignedDriverName: data['assignedDriverName']?.toString(),
      assignedDriverPhone: data['assignedDriverPhone']?.toString(),
      podRecipientName: data['podRecipientName']?.toString(),
      podRecipientRole: data['podRecipientRole']?.toString(),
      podNote: data['podNote']?.toString(),
      issueNote: data['issueNote']?.toString(),
      timeline: rawTimeline
          .whereType<Map>()
          .map((e) => SharedOrderStep.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      updatedAt: updated is Timestamp ? updated.toDate() : DateTime.now(),
    );
  }
}
