import 'package:flutter/material.dart';

enum DeliveryTaskStatus { perluDiantar, dalamRute, selesai, kendala }

class CargoItem {
  final String name;
  final String category;
  final int quantity;
  final String unit;
  final int weightKg;
  final String specNote;
  final String? badgeText;
  final bool isAmberBadge;
  final String podConditionDesc;
  int verifiedCount;
  bool isChecked;

  CargoItem({
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.weightKg,
    required this.specNote,
    this.badgeText,
    this.isAmberBadge = false,
    required this.podConditionDesc,
    int? verifiedCount,
    this.isChecked = true,
  }) : verifiedCount = verifiedCount ?? quantity;
}

class TimelineStep {
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isCompleted;
  final bool isCurrent;

  const TimelineStep({
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    this.isCompleted = false,
    this.isCurrent = false,
  });
}

class DeliveryTask {
  final String doNumber;
  final String sjNumber;
  final String shortCode;
  DeliveryTaskStatus status;
  final String targetTime;
  final String etaLabel;
  String? completedTime;
  final double distanceKm;
  final String? priorityLabel;
  final String storeName;
  final String storeShortName;
  final String storeBranch;
  final String loadingZone;
  final String adminName;
  final String adminPhone;
  final String foremanName;
  final String foremanPhone;
  final String customerName;
  final String customerRole;
  final String customerPhone;
  final String address;
  final String landmark;
  final String specialAddressNote;
  final String truckAccessNote;
  final String driverAccessNote;
  final String vehicleName;
  final String plateNumber;
  final int uangJalan;
  final List<CargoItem> items;
  final int capacityPercent;
  final String? issueResolutionNote;
  final String? podSummaryText;
  final String? podBadgeText;
  String? loadingConstraintNote;
  String? podRecipientName;
  String? podRecipientRole;
  String? podRecipientPhone;
  String? podAdditionalNote;
  bool hasLoadingPhoto;
  bool hasPodPhoto1;
  bool hasPodPhoto2;
  bool hasSignature;
  String? customLoadingPhotoPath;
  String? customPodPhoto1Path;
  String? customPodPhoto2Path;
  List<Offset?> signaturePoints;
  final List<TimelineStep> timeline;

  DeliveryTask({
    required this.doNumber,
    required this.sjNumber,
    required this.shortCode,
    required this.status,
    required this.targetTime,
    required this.etaLabel,
    this.completedTime,
    required this.distanceKm,
    this.priorityLabel,
    required this.storeName,
    required this.storeShortName,
    required this.storeBranch,
    required this.loadingZone,
    required this.adminName,
    required this.adminPhone,
    required this.foremanName,
    required this.foremanPhone,
    required this.customerName,
    required this.customerRole,
    required this.customerPhone,
    required this.address,
    required this.landmark,
    required this.specialAddressNote,
    required this.truckAccessNote,
    required this.driverAccessNote,
    required this.vehicleName,
    required this.plateNumber,
    required this.uangJalan,
    required this.items,
    required this.capacityPercent,
    this.issueResolutionNote,
    this.podSummaryText,
    this.podBadgeText,
    this.loadingConstraintNote,
    this.podRecipientName,
    this.podRecipientRole,
    this.podRecipientPhone,
    this.podAdditionalNote,
    this.hasLoadingPhoto = true,
    this.hasPodPhoto1 = true,
    this.hasPodPhoto2 = true,
    this.hasSignature = false,
    this.customLoadingPhotoPath,
    this.customPodPhoto1Path,
    this.customPodPhoto2Path,
    List<Offset?>? signaturePoints,
    required this.timeline,
  }) : signaturePoints = signaturePoints ?? [];

  int get totalWeightKg => items.fold(0, (sum, item) => sum + item.weightKg);

  String get itemsSummary =>
      items.map((e) => '${e.quantity} ${e.unit} ${e.name.split(' (').first}').join(' • ');
}

class DriverProfile {
  final String name;
  final String role;
  final String nik;
  final String kurirId;
  final String phone;
  final String storeName;
  final String branchAddress;
  final String workSchedule;
  final String vehicle;
  final String plateNumber;
  final String maxCapacity;
  final String kirStatus;
  final String dispatcherName;
  final String dispatcherPhone;
  int totalDoMonth;
  final double slaPercent;
  final double totalTonase;
  final double rating;
  final int reviewCount;
  int walletBalance;
  int tripsToday;
  final int targetTripsToday;
  final int bonusAmount;
  final String avatarPath;

  DriverProfile({
    required this.name,
    required this.role,
    required this.nik,
    required this.kurirId,
    required this.phone,
    required this.storeName,
    required this.branchAddress,
    required this.workSchedule,
    required this.vehicle,
    required this.plateNumber,
    required this.maxCapacity,
    required this.kirStatus,
    required this.dispatcherName,
    required this.dispatcherPhone,
    required this.totalDoMonth,
    required this.slaPercent,
    required this.totalTonase,
    required this.rating,
    required this.reviewCount,
    required this.walletBalance,
    required this.tripsToday,
    required this.targetTripsToday,
    required this.bonusAmount,
    this.avatarPath = 'assets/images/driver_avatar.jpg',
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'KR';
    if (parts.length == 1) {
      final word = parts.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class KurirAccount {
  final String username;
  final String password;
  final DriverProfile profile;

  const KurirAccount({
    required this.username,
    required this.password,
    required this.profile,
  });
}

class TechnicalIssueReport {
  final String ticketId;
  final String category;
  final String? doReference;
  final String description;
  final DateTime createdAt;
  final int photoCount;

  const TechnicalIssueReport({
    required this.ticketId,
    required this.category,
    this.doReference,
    required this.description,
    required this.createdAt,
    required this.photoCount,
  });
}
