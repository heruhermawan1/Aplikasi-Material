import 'package:flutter/material.dart';

enum DriverStatus { kirim, standby, servis }

/// Data lengkap satu supir/armada.
class DriverData {
  final String id;
  final String name;
  final String platNomor;
  final String kendaraan;
  final String phone;
  DriverStatus status;

  // identifikasi
  final String? simClass; // SIM B1, SIM C, SIM A
  final String? drv; // kode DRV-042
  final double? ratingVal;
  final double? speedKmh;

  // foto
  final String? assetPath; // assets/drivers/satria.png

  // kirim
  final String? tujuan;
  final String? eta;
  final double? muatanTon;
  final double? muatanMaxTon;
  final String? muatanLabel;
  final String? doNumber;

  // standby
  final String? lokasi;
  final String? kapasitasMax;
  final String? kesiapan;

  // servis
  final String? servisPekerjaan;
  final String? servisSelesai;
  final List<String> servisLogs;

  DriverData({
    required this.id,
    required this.name,
    required this.platNomor,
    required this.kendaraan,
    required this.phone,
    this.status = DriverStatus.standby,
    this.simClass,
    this.drv,
    this.ratingVal,
    this.speedKmh,
    this.assetPath,
    this.tujuan,
    this.eta,
    this.muatanTon,
    this.muatanMaxTon,
    this.doNumber,
    this.muatanLabel,
    this.lokasi,
    this.kapasitasMax,
    this.kesiapan,
    this.servisPekerjaan,
    this.servisSelesai,
    List<String>? servisLogs,
  }) : servisLogs = servisLogs ?? [];

  String? get ratingStr => ratingVal?.toStringAsFixed(1);

  Color get statusColor {
    switch (status) {
      case DriverStatus.kirim:
        return const Color(0xFF2563EB);
      case DriverStatus.standby:
        return const Color(0xFF16A34A);
      case DriverStatus.servis:
        return const Color(0xFFD97706);
    }
  }

  String get statusLabel {
    switch (status) {
      case DriverStatus.kirim:
        return 'Sedang Kirim';
      case DriverStatus.standby:
        return 'Standby Depo';
      case DriverStatus.servis:
        return 'Servis';
    }
  }
}
