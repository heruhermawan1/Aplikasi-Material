class AppConstants {
  // App Info
  static const String appName = 'MaterialKu';
  static const String appTagline = 'Solusi Material Bangunan Anda';
  static const String appVersion = '1.0.0';

  // Padding & Spacing
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 12.0;
  static const double paddingL = 16.0;
  static const double paddingXL = 20.0;
  static const double paddingXXL = 24.0;
  static const double paddingScreen = 16.0;

  // Border Radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusRound = 100.0;

  // Card elevation (using shadow instead)
  static const double cardBorderRadius = 16.0;

  // Product Units
  static const List<String> productUnits = [
    'pcs',
    'sak',
    'kg',
    'ton',
    'meter',
    'batang',
    'dus',
    'liter',
    'm²',
    'm³',
    'roll',
    'set',
    'unit',
  ];

  // Order Status
  static const String statusWaitingPayment = 'Menunggu Pembayaran';
  static const String statusProcessing = 'Diproses';
  static const String statusPacking = 'Dikemas';
  static const String statusShipping = 'Dikirim';
  static const String statusDone = 'Selesai';
  static const String statusCancelled = 'Dibatalkan';

  // Payment Methods
  static const List<String> paymentMethods = [
    'Transfer Bank',
    'Virtual Account',
    'QRIS',
    'E-Wallet',
    'COD',
    'Cash saat Pickup',
  ];

  // Shipping Methods
  static const List<String> shippingMethods = [
    'Pickup Toko',
    'Kurir Toko',
    'Delivery Reguler',
    'Delivery Express',
    'Truck Delivery',
  ];

  // Member Levels
  static const String memberBronze = 'Bronze';
  static const String memberSilver = 'Silver';
  static const String memberGold = 'Gold';
  static const String memberPlatinum = 'Platinum';
}
