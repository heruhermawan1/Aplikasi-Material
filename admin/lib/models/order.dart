import 'package:flutter/material.dart';

// Model pesanan (faktur) untuk operasional depo.
class AdminOrder {
  final String no;
  final String customer;
  final String customerDesc;
  final String items;
  final double total;
  final String
  status; // Menunggu | Diproses | Siap Muat | Dalam Rute | Dikirim | Selesai | Batal
  final String location;
  final String timeLabel;
  final String phone;
  final String? armada;
  final String payment; // Tunai | Transfer | QRIS | Bon

  const AdminOrder({
    required this.no,
    required this.customer,
    required this.customerDesc,
    required this.items,
    required this.total,
    required this.status,
    required this.location,
    required this.timeLabel,
    required this.phone,
    this.armada,
    this.payment = 'Tunai',
  });

  static const statusColors = <String, Color>{
    'Siap Muat': Color(0xFF16A34A),
    'Dalam Rute': Color(0xFF2563EB),
    'Dikirim': Color(0xFF2563EB),
    'Diproses': Color(0xFF7C3AED),
    'Selesai': Color(0xFF16A34A),
    'Menunggu': Color(0xFFD97706),
    'Kendala': Color(0xFFD97706),
    'Batal': Color(0xFFDC2626),
  };

  Color get statusColor => statusColors[status] ?? const Color(0xFF6B7280);

  AdminOrder copyWith({
    String? status,
    String? armada,
    String? items,
    double? total,
  }) {
    return AdminOrder(
      no: no,
      customer: customer,
      customerDesc: customerDesc,
      items: items ?? this.items,
      total: total ?? this.total,
      status: status ?? this.status,
      location: location,
      timeLabel: timeLabel,
      phone: phone,
      armada: armada ?? this.armada,
      payment: payment,
    );
  }
}
