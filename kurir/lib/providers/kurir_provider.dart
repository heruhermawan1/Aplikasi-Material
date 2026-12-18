import 'package:flutter/material.dart';
import 'package:matrial_shared/matrial_shared.dart';
import '../models/kurir_models.dart';

class KurirProvider extends ChangeNotifier {
  KurirProvider() {
    SharedOrderStore.instance.addListener(_onSharedOrdersChanged);
    _syncFromSharedOrders();
  }

  void _onSharedOrdersChanged() {
    _syncFromSharedOrders();
    notifyListeners();
  }

  @override
  void dispose() {
    SharedOrderStore.instance.removeListener(_onSharedOrdersChanged);
    super.dispose();
  }
  bool _isLoggedIn = false;
  bool _rememberMe = true;
  int _shellIndex = 0;

  bool _isReadyForDispatch = true;
  String? _activeDeliveryDo;

  // Suara & Preferensi Peta
  double volumePercent = 100;
  bool priorityRingtoneDnd = true;
  String selectedRingtone = 'Sirine Logistik Nyaring (High Pitch - 98 dB)';
  bool strongHapticVibration = true;
  bool lockscreenHeadsUp = true;
  String selectedMapApp = 'Google Maps';
  bool heavyTruckRouteFilter = true;
  bool autoOpenNavigationAfterVerify = true;
  bool autoDarkMapTheme = true;

  // Keamanan Akun
  bool biometricLock = true;
  bool twoFactorDispatch = true;
  bool autoLockWhileMoving = true;
  bool otherDevicesSignedOut = false;

  // SOP
  DateTime? lastSopConfirmedAt;

  // Issue Reports
  final List<TechnicalIssueReport> _issueReports = [
    TechnicalIssueReport(
      ticketId: 'TKT-261025-091',
      category: 'Masalah di Lokasi Proyek / Pelanggan',
      doReference: 'DO-251025-007 (Proyek Ruko Roti Galaxy)',
      description: 'Akses gang tertutup tenda hajatan warga. Dialihkan ke armada pick-up kecil.',
      createdAt: DateTime(2025, 10, 25, 13, 45),
      photoCount: 2,
    ),
  ];

  static final List<KurirAccount> _accounts = [
    KurirAccount(
      username: 'Udin',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Udin',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-016',
        kurirId: 'DRV-016',
        phone: '0812-9876-0003',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Dermaga Muat Gudang A',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Colt Diesel Double · 6 Roda',
        plateNumber: 'B 9481 TAB',
        maxCapacity: '8.0 Ton (Gross)',
        kirStatus: 'SIM B1 UMUM • Uji KIR & STNK Aktif',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 156,
        slaPercent: 99.2,
        totalTonase: 245.0,
        rating: 5.0,
        reviewCount: 142,
        walletBalance: 420000,
        tripsToday: 4,
        targetTripsToday: 7,
        bonusAmount: 50000,
        avatarPath: 'assets/images/Udin.jpg',
      ),
    ),
    KurirAccount(
      username: 'Parmin',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Parmin',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-033',
        kurirId: 'DRV-033',
        phone: '0812-9876-0007',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Jl. Pahlawan No. 88',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Tossa Viar Roda Tiga',
        plateNumber: 'B 6413 GH',
        maxCapacity: '0.5 Ton',
        kirStatus: 'SIM C • STNK Aktif s/d Nov 2026',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 118,
        slaPercent: 96.8,
        totalTonase: 42.5,
        rating: 4.5,
        reviewCount: 89,
        walletBalance: 260000,
        tripsToday: 3,
        targetTripsToday: 6,
        bonusAmount: 40000,
        avatarPath: 'assets/images/Parmin.jpg',
      ),
    ),
    KurirAccount(
      username: 'Edi',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Edi',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-012',
        kurirId: 'DRV-012',
        phone: '0812-9876-0005',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Parkir Depo Belakang',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'GranMax Pick-up Bak Terbuka',
        plateNumber: 'B 6161 TAB',
        maxCapacity: '1.1 Ton',
        kirStatus: 'SIM B1 • Uji KIR & STNK Aktif',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 134,
        slaPercent: 97.5,
        totalTonase: 98.0,
        rating: 4.7,
        reviewCount: 105,
        walletBalance: 310000,
        tripsToday: 4,
        targetTripsToday: 7,
        bonusAmount: 50000,
        avatarPath: 'assets/images/Edi.jpg',
      ),
    ),
    KurirAccount(
      username: 'Dina',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Dina',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-083',
        kurirId: 'DRV-083',
        phone: '0812-9876-0004',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Jl. Pahlawan No. 88',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Pick-up · Suzuki Carry',
        plateNumber: 'B 3321 SKL',
        maxCapacity: '1.0 Ton',
        kirStatus: 'SIM A • Uji KIR & STNK Aktif',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 112,
        slaPercent: 97.9,
        totalTonase: 84.2,
        rating: 4.8,
        reviewCount: 94,
        walletBalance: 295000,
        tripsToday: 2,
        targetTripsToday: 6,
        bonusAmount: 45000,
        avatarPath: 'assets/images/Dina.jpg',
      ),
    ),
    KurirAccount(
      username: 'Majir',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Majir',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-005',
        kurirId: 'DRV-005',
        phone: '0812-9876-0006',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Gudang Besi Rak B',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Truk Canter Fuso',
        plateNumber: 'B 7712 MND',
        maxCapacity: '5.0 Ton',
        kirStatus: 'SIM B2 • Uji KIR & STNK Aktif',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 129,
        slaPercent: 97.1,
        totalTonase: 215.6,
        rating: 4.6,
        reviewCount: 110,
        walletBalance: 380000,
        tripsToday: 3,
        targetTripsToday: 6,
        bonusAmount: 50000,
        avatarPath: 'assets/images/Majir.jpg',
      ),
    ),
    KurirAccount(
      username: 'Rinto',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Rinto',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-042',
        kurirId: 'DRV-042',
        phone: '0812-9876-0001',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Jl. Pahlawan No. 88',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Engkel 4 Roda · Isuzu Elf',
        plateNumber: 'B 9042 KCA',
        maxCapacity: '4.0 Ton',
        kirStatus: 'SIM B1 • Uji KIR & STNK Aktif',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 142,
        slaPercent: 98.5,
        totalTonase: 168.4,
        rating: 4.9,
        reviewCount: 128,
        walletBalance: 340000,
        tripsToday: 5,
        targetTripsToday: 7,
        bonusAmount: 50000,
        avatarPath: 'assets/images/Rinto.jpg',
      ),
    ),
    KurirAccount(
      username: 'Ropi',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Ropi',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-079',
        kurirId: 'DRV-079',
        phone: '0812-9876-0002',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Jl. Pahlawan No. 88',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Motor Roda Tiga · Viar 200',
        plateNumber: 'B 6612 PQR',
        maxCapacity: '0.5 Ton',
        kirStatus: 'SIM C • STNK Aktif s/d Nov 2026',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 125,
        slaPercent: 98.1,
        totalTonase: 48.0,
        rating: 4.8,
        reviewCount: 97,
        walletBalance: 280000,
        tripsToday: 4,
        targetTripsToday: 7,
        bonusAmount: 45000,
        avatarPath: 'assets/images/Ropi.jpg',
      ),
    ),
    KurirAccount(
      username: 'kurir_andi',
      password: 'TunasHarapan42',
      profile: DriverProfile(
        name: 'Andi Setiawan',
        role: 'Driver Logistik Armada Tetap',
        nik: 'TBMS-042',
        kurirId: 'KUR-BKS-042',
        phone: '+62 812-3456-7890',
        storeName: 'Toko Bangunan Tunas Harapan',
        branchAddress: 'Cabang Bekasi Timur • Jl. Pahlawan No. 88',
        workSchedule: 'Senin - Sabtu (08:00 - 17:00 WIB)',
        vehicle: 'Isuzu Elf 4 Roda (Flatbed)',
        plateNumber: 'B 9482 KCA',
        maxCapacity: '~2.500 kg',
        kirStatus: 'Uji KIR & STNK Aktif s/d Nov 2026',
        dispatcherName: 'Pak Hendra (Dispatch Pusat)',
        dispatcherPhone: '0812-9988-7766',
        totalDoMonth: 142,
        slaPercent: 98.5,
        totalTonase: 168.4,
        rating: 4.9,
        reviewCount: 128,
        walletBalance: 340000,
        tripsToday: 5,
        targetTripsToday: 7,
        bonusAmount: 50000,
        avatarPath: 'assets/images/driver_avatar.jpg',
      ),
    ),
  ];

  late DriverProfile _activeDriver = _accounts.first.profile;
  DriverProfile get driver => _activeDriver;
  List<KurirAccount> get accounts => List.unmodifiable(_accounts);

  final List<DeliveryTask> _tasks = [
    DeliveryTask(
      doNumber: '#DO-261025-014',
      sjNumber: 'SJ-261025-014',
      shortCode: 'DO-014',
      status: DeliveryTaskStatus.perluDiantar,
      targetTime: 'Target: 10:30 WIB',
      etaLabel: 'Est. 11:15',
      distanceKm: 4.2,
      priorityLabel: 'Prioritas #1',
      storeName: 'TB Makmur Sentosa (Internal Armada)',
      storeShortName: 'TB Makmur Sentosa',
      storeBranch: 'Armada Standby Toko Kranji',
      loadingZone: 'Zona Pintu Muat B • Mandor: Pak Joko',
      adminName: 'Pak Hendra',
      adminPhone: '0812-9988-7766',
      foremanName: 'Pak Joko',
      foremanPhone: '0812-3456-7890',
      customerName: 'Bpk. Ilham Maulana',
      customerRole: 'Penerima Lapangan • Proyek Perumahan',
      customerPhone: '0813-8877-4455',
      address: 'Proyek Ruko Kenanga No. 12, RT 03/RW 05, Bekasi Timur',
      landmark: 'Patokan sebelah Depot Air Bersih',
      specialAddressNote:
          '"Masuk gang setelah pos ronda, material tolong diturunkan di samping garasi."',
      truckAccessNote:
          'Akses Masuk: Muatan semen 20 sak & besi 10 btg. Kabel listrik agak rendah di depan gapura gang, harap kurangi kecepatan dan perhatikan tinggi bak truk.',
      driverAccessNote: 'Akses pick-up aman, dibantu kuli muat di gudang.',
      vehicleName: 'Isuzu Elf 4 Roda (Flatbed)',
      plateNumber: 'B 9482 KCA',
      uangJalan: 45000,
      capacityPercent: 88,
      podRecipientName: 'Bpk. Ilham Maulana',
      podRecipientRole: 'Pemilik Langsung',
      items: [
        CargoItem(
          name: 'Semen Tiga Roda (50 kg)',
          category: 'Semen Portland Komposit (PCC)',
          quantity: 20,
          unit: 'Sak',
          weightKg: 1000,
          specNote: 'Sak utuh & tidak robek',
          badgeText: 'Wajib Ditutup Terpal',
          isAmberBadge: true,
          podConditionDesc: 'Kondisi Baik & Utuh, zak rapi kering, tidak mengeras',
        ),
        CargoItem(
          name: 'Besi Beton Polos 10mm SNI',
          category: 'Baja Tulangan',
          quantity: 10,
          unit: 'Batang',
          weightKg: 50,
          specNote: 'Sudah ditekuk U & ikat kawat bendrat',
          badgeText: 'Baja Tulangan',
          isAmberBadge: false,
          podConditionDesc: 'Sesuai Spek & Lurus, toleransi presisi standar proyek',
        ),
      ],
      timeline: const [
        TimelineStep(
          title: 'Ditugaskan oleh Admin Toko (Pak Hendra)',
          subtitle: 'Surat jalan diterbitkan dari sistem toko',
          timeLabel: '09:00 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Dikonfirmasi Kurir Armada',
          subtitle: 'Andi Setiawan mengonfirmasi armada Isuzu Elf',
          timeLabel: '09:15 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Pemuatan di Halaman Toko & Verifikasi Material',
          subtitle: 'Cek fisik semen & pengikatan tali bak armada',
          timeLabel: 'Sekarang',
          isCurrent: true,
        ),
        TimelineStep(
          title: 'Pengantaran ke Lokasi Proyek & Bukti POD',
          subtitle: 'Foto serah terima material di lokasi & tanda tangan',
          timeLabel: 'Berikutnya',
        ),
      ],
    ),
    DeliveryTask(
      doNumber: '#DO-261025-015',
      sjNumber: 'SJ-261025-015',
      shortCode: 'DO-015',
      status: DeliveryTaskStatus.dalamRute,
      targetTime: 'ETA 11:15 WIB',
      etaLabel: 'ETA 11:15 WIB',
      distanceKm: 7.5,
      priorityLabel: 'Aktif',
      storeName: 'TB Makmur Sentosa (Internal Armada)',
      storeShortName: 'TB Makmur Sentosa',
      storeBranch: 'Armada Standby Toko Kranji',
      loadingZone: 'Zona Pintu Muat A • Mandor: Pak Joko',
      adminName: 'Pak Hendra',
      adminPhone: '0812-9988-7766',
      foremanName: 'Pak Joko',
      foremanPhone: '0812-3456-7890',
      customerName: 'PT Maju Karya (Pak Hendra)',
      customerRole: 'Kontraktor Gudang • Proyek Industri',
      customerPhone: '0812-7766-1122',
      address: 'Kawasan Industri Tambun Selatan Blok F-12, Bekasi',
      landmark: 'Depan Gerbang Logistik Sektor 2',
      specialAddressNote:
          '"Lapor ke pos satpam proyek dulu sebelum masuk dermaga bongkar."',
      truckAccessNote:
          'Jalan cor beton lebar 8 meter, bebas portal. Maksimal kecepatan di area kawasan 25 km/jam.',
      driverAccessNote: 'Forklift proyek siap membantu pembongkaran.',
      vehicleName: 'Isuzu Elf 4 Roda (Flatbed)',
      plateNumber: 'B 9482 KCA',
      uangJalan: 65000,
      capacityPercent: 62,
      podRecipientName: 'Bpk. Budi Santoso',
      podRecipientRole: 'Mandor Proyek',
      items: [
        CargoItem(
          name: 'Genteng Metal Pasir',
          category: 'Atap & Penutup Bangunan',
          quantity: 50,
          unit: 'Lembar',
          weightKg: 320,
          specNote: 'Ikat sabuk ratchet & pasang pelindung sudut',
          badgeText: 'Material Lembaran',
          isAmberBadge: true,
          podConditionDesc: 'Warna sesuai order, tidak penyok atau tergores',
        ),
      ],
      timeline: const [
        TimelineStep(
          title: 'Ditugaskan oleh Admin Toko (Pak Hendra)',
          subtitle: 'Surat jalan diterbitkan dari sistem toko',
          timeLabel: '09:30 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Muatan Terverifikasi & Berangkat',
          subtitle: '50 Lembar Genteng Metal Pasir terikat rapi',
          timeLabel: '10:05 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Dalam Perjalanan ke Lokasi Proyek',
          subtitle: 'Estimasi tiba 11:15 WIB (7.5 km)',
          timeLabel: 'Sekarang',
          isCurrent: true,
        ),
        TimelineStep(
          title: 'Serah Terima & Bukti POD',
          subtitle: 'Foto dokumentasi & tanda tangan digital mandor',
          timeLabel: 'Berikutnya',
        ),
      ],
    ),
    DeliveryTask(
      doNumber: '#DO-261025-012',
      sjNumber: 'SJ-261025-012',
      shortCode: 'DO-012',
      status: DeliveryTaskStatus.selesai,
      targetTime: 'Selesai 09:15 WIB',
      etaLabel: '09:15 WIB',
      completedTime: '26 Okt, 09:15 WIB',
      distanceKm: 6.8,
      storeName: 'Toko Bangunan Tunas Harapan',
      storeShortName: 'TB Tunas Harapan',
      storeBranch: 'Cabang Bekasi Timur',
      loadingZone: 'Zona Pintu Muat A • Mandor: Pak Joko',
      adminName: 'Pak Hendra',
      adminPhone: '0812-9988-7766',
      foremanName: 'Pak Joko',
      foremanPhone: '0812-3456-7890',
      customerName: 'Pak Hendra (Mandor Proyek)',
      customerRole: 'Mandor Proyek • Perumahan Tambun',
      customerPhone: '0815-1234-9900',
      address: 'Cluster Palm Indah Blok D-08, Tambun',
      landmark: 'Sebelah Pos Keamanan Utama',
      specialAddressNote: '"Taruh di teras depan kavling D-08."',
      truckAccessNote: 'Portal utama tinggi 3.2m, aman untuk Isuzu Elf.',
      driverAccessNote: 'Sudah diterima mandor di lokasi.',
      vehicleName: 'Isuzu Elf 4 Roda (Flatbed)',
      plateNumber: 'B 9482 KCA',
      uangJalan: 45000,
      capacityPercent: 48,
      podSummaryText: 'Diterima Mandor • Foto Bongkar Valid',
      podBadgeText: 'Tervalidasi',
      podRecipientName: 'Pak Hendra',
      podRecipientRole: 'Mandor Proyek',
      hasSignature: true,
      items: [
        CargoItem(
          name: 'Triplek 9mm Palem',
          category: 'Material Kayu & Cor',
          quantity: 40,
          unit: 'Lbr',
          weightKg: 420,
          specNote: 'Tutup plastik anti air',
          podConditionDesc: '40 lembar lengkap, kering dan sudut utuh',
        ),
        CargoItem(
          name: 'Paku Cor 3 Inch',
          category: 'Material Kayu & Cor',
          quantity: 5,
          unit: 'Dus',
          weightKg: 30,
          specNote: 'Segel dus utuh',
          podConditionDesc: '5 dus segel pabrik utuh',
        ),
      ],
      timeline: const [
        TimelineStep(
          title: 'Ditugaskan oleh Admin Toko',
          subtitle: 'Surat jalan diterbitkan',
          timeLabel: '07:45 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Berangkat dari Pangkalan',
          subtitle: 'Muatan kayu & cor terverifikasi',
          timeLabel: '08:20 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Bukti POD Terkirim',
          subtitle: 'Diterima Mandor • Foto Bongkar Valid',
          timeLabel: '09:15 WIB',
          isCompleted: true,
        ),
      ],
    ),
    DeliveryTask(
      doNumber: '#DO-261025-009',
      sjNumber: 'SJ-261025-009',
      shortCode: 'DO-009',
      status: DeliveryTaskStatus.selesai,
      targetTime: 'Selesai 08:05 WIB',
      etaLabel: '08:05 WIB',
      completedTime: '26 Okt, 08:05 WIB',
      distanceKm: 5.4,
      storeName: 'Toko Bangunan Tunas Harapan',
      storeShortName: 'TB Tunas Harapan',
      storeBranch: 'Cabang Bekasi Timur',
      loadingZone: 'Zona Pintu Muat B',
      adminName: 'Pak Hendra',
      adminPhone: '0812-9988-7766',
      foremanName: 'Pak Joko',
      foremanPhone: '0812-3456-7890',
      customerName: 'Ibu Ratna (TB Sumber Abadi)',
      customerRole: 'Mitra Toko • Kalimalang',
      customerPhone: '0813-2244-6688',
      address: 'Perum Rawalumbu Jembatan 5, Blok C / Kalimalang',
      landmark: 'Ruko Cat Warna Biru',
      specialAddressNote: '"Bongkar lewat pintu gudang samping."',
      truckAccessNote: 'Akses jalan raya Kalimalang lancar.',
      driverAccessNote: 'Tunai lunas saat serah terima.',
      vehicleName: 'Isuzu Elf 4 Roda (Flatbed)',
      plateNumber: 'B 9482 KCA',
      uangJalan: 35000,
      capacityPercent: 30,
      podSummaryText: 'TTD Penerima Valid • 2 Foto Dokumentasi Geotag',
      podBadgeText: 'Lengkap',
      podRecipientName: 'Ibu Ratna',
      podRecipientRole: 'Pemilik Langsung',
      hasSignature: true,
      items: [
        CargoItem(
          name: 'Cat Tembok 20kg',
          category: 'Cat & Finishing',
          quantity: 10,
          unit: 'Kaleng',
          weightKg: 200,
          specNote: 'Susun 1 lapis, ikat tali pengaman',
          podConditionDesc: '10 kaleng tertutup rapat, tidak bocor',
        ),
      ],
      timeline: const [
        TimelineStep(
          title: 'Ditugaskan oleh Admin Toko',
          subtitle: 'Surat jalan diterbitkan',
          timeLabel: '07:05 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Berangkat & Pengantaran',
          subtitle: 'Rute Kalimalang lancar',
          timeLabel: '07:30 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Selesai & POD Terverifikasi',
          subtitle: 'Diterima oleh Ibu Ratna',
          timeLabel: '08:05 WIB',
          isCompleted: true,
        ),
      ],
    ),
    DeliveryTask(
      doNumber: '#DO-251025-007',
      sjNumber: 'SJ-251025-007',
      shortCode: 'DO-007',
      status: DeliveryTaskStatus.kendala,
      targetTime: 'Kendala Teratasi',
      etaLabel: '14:00 WIB',
      completedTime: '25 Okt, 14:00 WIB',
      distanceKm: 5.1,
      storeName: 'Toko Bangunan Tunas Harapan',
      storeShortName: 'TB Tunas Harapan',
      storeBranch: 'Cabang Bekasi Timur',
      loadingZone: 'Area Curah Pasir',
      adminName: 'Pak Hendra',
      adminPhone: '0812-9988-7766',
      foremanName: 'Pak Joko',
      foremanPhone: '0812-3456-7890',
      customerName: 'Proyek Ruko Roti Galaxy',
      customerRole: 'Proyek Komersial • Grand Galaxy',
      customerPhone: '0812-9000-8811',
      address: 'Ruko Grand Galaxy City Blok RRG, Bekasi Selatan',
      landmark: 'Seberang Taman Galaxy',
      specialAddressNote: '"Koordinasi jika akses gang utama tertutup."',
      truckAccessNote: 'Gang perumahan padat saat akhir pekan.',
      driverAccessNote: 'Muatan curah dialihkan armada L300.',
      vehicleName: 'Isuzu Elf / Pick-up L300',
      plateNumber: 'B 9482 KCA',
      uangJalan: 55000,
      capacityPercent: 95,
      issueResolutionNote:
          'Akses gang tertutup tenda hajatan warga. Dispatch toko mengalihkan muatan ke armada Pick-up kecil (L300).',
      items: [
        CargoItem(
          name: 'Pasir Bangka Curah (4 m³ / ~5.200 kg)',
          category: 'Material Curah Tonase Tinggi',
          quantity: 1,
          unit: 'Dumptruk',
          weightKg: 5200,
          specNote: 'Tutup terpal penuh anti tumpah',
          podConditionDesc: '4 m³ pasir curah terkirim bertahap via L300',
        ),
      ],
      timeline: const [
        TimelineStep(
          title: 'Berangkat dari Pangkalan',
          subtitle: 'Muatan pasir curah 4 m³',
          timeLabel: '13:00 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Kendala Akses Dilaporkan',
          subtitle: 'Gang tertutup tenda hajatan warga',
          timeLabel: '13:25 WIB',
          isCompleted: true,
        ),
        TimelineStep(
          title: 'Dialihkan ke Pick-up L300 & Selesai',
          subtitle: 'Koordinasi Dispatch Pak Hendra',
          timeLabel: '14:00 WIB',
          isCompleted: true,
        ),
      ],
    ),
  ];

  bool get isLoggedIn => _isLoggedIn;
  bool get rememberMe => _rememberMe;
  int get shellIndex => _shellIndex;
  bool get isReadyForDispatch => _isReadyForDispatch;
  final List<DeliveryTask> _syncedTasks = [];

  List<DeliveryTask> get tasks => List.unmodifiable([..._syncedTasks, ..._tasks]);
  List<TechnicalIssueReport> get issueReports => List.unmodifiable(_issueReports);

  void _syncFromSharedOrders() {
    final relevant = SharedOrderStore.instance.orders.where(
      (o) =>
          o.status == 'Siap Muat' ||
          o.status == 'Dalam Rute' ||
          o.status == 'Dikirim' ||
          o.status == 'Selesai' ||
          o.status == 'Kendala',
    );

    _syncedTasks
      ..clear()
      ..addAll(relevant.map(_toDeliveryTask));
  }

  DeliveryTask _toDeliveryTask(SharedOrder o) {
    final status = switch (o.status) {
      'Dalam Rute' || 'Dikirim' => DeliveryTaskStatus.dalamRute,
      'Selesai' => DeliveryTaskStatus.selesai,
      'Kendala' => DeliveryTaskStatus.kendala,
      _ => DeliveryTaskStatus.perluDiantar,
    };

    final doNum = o.doNumber.isNotEmpty ? o.doNumber : '#${o.orderNumber}';
    final sjNum = o.sjNumber.isNotEmpty ? o.sjNumber : 'SJ-${o.orderNumber}';
    final short = o.orderNumber.length > 8
        ? o.orderNumber.substring(o.orderNumber.length - 8)
        : o.orderNumber;

    return DeliveryTask(
      doNumber: doNum,
      sjNumber: sjNum,
      shortCode: short,
      status: status,
      targetTime: status == DeliveryTaskStatus.selesai
          ? 'Selesai'
          : 'Target: Hari ini',
      etaLabel: status == DeliveryTaskStatus.selesai ? 'Terkirim' : 'Est. 1-2 jam',
      completedTime: status == DeliveryTaskStatus.selesai
          ? '${o.updatedAt.hour.toString().padLeft(2, '0')}:${o.updatedAt.minute.toString().padLeft(2, '0')} WIB'
          : null,
      distanceKm: 4.5,
      priorityLabel: status == DeliveryTaskStatus.perluDiantar ? 'Order Baru' : 'Aktif',
      storeName: driver.storeName,
      storeShortName: 'TB Tunas Harapan',
      storeBranch: driver.branchAddress,
      loadingZone: 'Zona Pintu Muat Utama',
      adminName: driver.dispatcherName,
      adminPhone: driver.dispatcherPhone,
      foremanName: 'Mandor Gudang',
      foremanPhone: driver.dispatcherPhone,
      customerName: o.customerName,
      customerRole: 'Pelanggan • ${o.paymentMethod}',
      customerPhone: o.customerPhone.isNotEmpty ? o.customerPhone : '-',
      address: o.customerAddress,
      landmark: o.customerNote.isNotEmpty ? o.customerNote : 'Sesuai titik alamat',
      specialAddressNote:
          o.customerNote.isNotEmpty ? '"${o.customerNote}"' : '"Hubungi penerima saat tiba."',
      truckAccessNote: 'Pengiriman via ${o.assignedArmada ?? driver.vehicle}',
      driverAccessNote: 'Order ${o.orderNumber} (${o.shippingMethod})',
      vehicleName: o.assignedArmada ?? driver.vehicle,
      plateNumber: o.assignedPlate ?? driver.plateNumber,
      uangJalan: o.shippingCost > 0 ? o.shippingCost.toInt() : 45000,
      capacityPercent: 75,
      podRecipientName: o.podRecipientName ?? o.customerName,
      podRecipientRole: o.podRecipientRole ?? 'Pemilik Langsung',
      podAdditionalNote: o.podNote,
      issueResolutionNote: o.issueNote,
      hasSignature: status == DeliveryTaskStatus.selesai,
      items: o.items.isNotEmpty
          ? o.items
              .map(
                (i) => CargoItem(
                  name: i.name,
                  category: i.category,
                  quantity: i.quantity,
                  unit: i.unit,
                  weightKg: (i.weightKg * i.quantity).round(),
                  specNote: 'Sesuai surat jalan ${o.orderNumber}',
                  podConditionDesc: '${i.quantity} ${i.unit} kondisi baik & lengkap',
                ),
              )
              .toList()
          : [
              CargoItem(
                name: 'Material Bangunan (${o.orderNumber})',
                category: 'Material',
                quantity: 1,
                unit: 'Paket',
                weightKg: 100,
                specNote: 'Sesuai faktur pesanan',
                podConditionDesc: 'Lengkap & kondisi baik',
              ),
            ],
      timeline: o.timeline.isNotEmpty
          ? o.timeline
              .map(
                (s) => TimelineStep(
                  title: s.title,
                  subtitle: s.subtitle,
                  timeLabel: s.timeLabel,
                  isCompleted: s.isCompleted,
                  isCurrent: s.isCurrent,
                ),
              )
              .toList()
          : const [
              TimelineStep(
                title: 'Ditugaskan oleh Admin Toko',
                subtitle: 'Pesanan siap dimuat ke armada',
                timeLabel: 'Baru saja',
                isCurrent: true,
              ),
            ],
    );
  }

  DeliveryTask get primaryAssignment {
    final all = tasks;
    return all.firstWhere(
      (t) => t.status == DeliveryTaskStatus.perluDiantar,
      orElse: () => all.firstWhere(
        (t) => t.status == DeliveryTaskStatus.dalamRute,
        orElse: () => all.first,
      ),
    );
  }

  DeliveryTask get activeNavigationTask {
    final all = tasks;
    if (_activeDeliveryDo != null) {
      final found = all.where((t) => t.doNumber == _activeDeliveryDo);
      if (found.isNotEmpty) return found.first;
    }
    return all.firstWhere(
      (t) => t.status == DeliveryTaskStatus.dalamRute,
      orElse: () => primaryAssignment,
    );
  }

  List<DeliveryTask> get todayCompletedTasks =>
      tasks.where((t) => t.status == DeliveryTaskStatus.selesai).toList();

  List<DeliveryTask> get historyTasks => tasks
      .where((t) =>
          t.status == DeliveryTaskStatus.selesai ||
          t.status == DeliveryTaskStatus.kendala)
      .toList();

  void setRememberMe(bool value) {
    _rememberMe = value;
    notifyListeners();
  }

  String _normalizePhone(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('62')) return '0${digits.substring(2)}';
    return digits;
  }

  String? login(String username, String password) {
    final query = username.trim().toLowerCase();
    final queryPhone = _normalizePhone(username);
    KurirAccount? matched;
    for (final account in _accounts) {
      final matchesUsername = account.username.toLowerCase() == query;
      final matchesPhone =
          queryPhone.isNotEmpty && _normalizePhone(account.profile.phone) == queryPhone;
      if (matchesUsername || matchesPhone) {
        matched = account;
        break;
      }
    }
    if (matched == null) {
      return 'Username atau nomor HP tidak terdaftar';
    }
    if (matched.password != password) {
      return 'Kata sandi salah';
    }
    _activeDriver = matched.profile;
    _isLoggedIn = true;
    _shellIndex = 0;
    notifyListeners();
    return null;
  }

  void logout() {
    _isLoggedIn = false;
    _shellIndex = 0;
    notifyListeners();
  }

  void setShellIndex(int index) {
    _shellIndex = index;
    notifyListeners();
  }

  void toggleReadyForDispatch(bool value) {
    _isReadyForDispatch = value;
    SharedArmadaStore.instance.updateDriverStatus(
      SharedDriverStatus(
        driverId: driver.kurirId,
        name: driver.name,
        phone: driver.phone,
        plateNumber: driver.plateNumber,
        vehicle: driver.vehicle,
        readyForDispatch: value,
        status: value ? 'Standby' : 'Off',
        activeDoNumber: _activeDeliveryDo,
        updatedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void withdrawWallet(int amount) {
    if (amount > 0 && amount <= driver.walletBalance) {
      driver.walletBalance -= amount;
      notifyListeners();
    }
  }

  void confirmLoadingAndDepart(
    String doNumber, {
    String? constraintNote,
    String? customPhotoPath,
  }) {
    final idx = _tasks.indexWhere((t) => t.doNumber == doNumber);
    if (idx != -1) {
      _tasks[idx].status = DeliveryTaskStatus.dalamRute;
      _tasks[idx].loadingConstraintNote = constraintNote;
      _tasks[idx].hasLoadingPhoto = true;
      if (customPhotoPath != null) {
        _tasks[idx].customLoadingPhotoPath = customPhotoPath;
      }
    }
    _activeDeliveryDo = doNumber;
    SharedOrderStore.instance.markDepartedByCourier(
      doNumber,
      constraintNote: constraintNote,
    );
    SharedArmadaStore.instance.updateDriverStatus(
      SharedDriverStatus(
        driverId: driver.kurirId,
        name: driver.name,
        phone: driver.phone,
        plateNumber: driver.plateNumber,
        vehicle: driver.vehicle,
        readyForDispatch: _isReadyForDispatch,
        status: 'Kirim',
        activeDoNumber: doNumber,
        updatedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void submitPodCompletion(
    String doNumber, {
    required String recipientName,
    required String recipientRole,
    required String recipientPhone,
    required List<Offset?> signaturePoints,
    String? additionalNote,
    String? photo1Path,
    String? photo2Path,
  }) {
    final idx = _tasks.indexWhere((t) => t.doNumber == doNumber);
    var uangJalan = 45000;
    if (idx != -1) {
      final task = _tasks[idx];
      uangJalan = task.uangJalan;
      task.status = DeliveryTaskStatus.selesai;
      task.completedTime = 'Hari ini';
      task.podRecipientName = recipientName;
      task.podRecipientRole = recipientRole;
      task.podRecipientPhone = recipientPhone;
      task.podAdditionalNote = additionalNote;
      task.hasPodPhoto1 = true;
      task.hasPodPhoto2 = true;
      task.hasSignature = true;
      task.signaturePoints = List.of(signaturePoints);
      if (photo1Path != null) task.customPodPhoto1Path = photo1Path;
      if (photo2Path != null) task.customPodPhoto2Path = photo2Path;
    } else {
      final sIdx = _syncedTasks.indexWhere((t) => t.doNumber == doNumber);
      if (sIdx != -1) {
        uangJalan = _syncedTasks[sIdx].uangJalan;
      }
    }

    SharedOrderStore.instance.markCompletedWithPod(
      orderNumber: doNumber,
      recipientName: recipientName,
      recipientRole: recipientRole,
      note: additionalNote,
    );
    SharedArmadaStore.instance.updateDriverStatus(
      SharedDriverStatus(
        driverId: driver.kurirId,
        name: driver.name,
        phone: driver.phone,
        plateNumber: driver.plateNumber,
        vehicle: driver.vehicle,
        readyForDispatch: _isReadyForDispatch,
        status: 'Standby',
        activeDoNumber: null,
        updatedAt: DateTime.now(),
      ),
    );

    driver.tripsToday += 1;
    driver.totalDoMonth += 1;
    driver.walletBalance += uangJalan;
    notifyListeners();
  }

  void updateSoundAndMapPreferences({
    required double volume,
    required bool priorityDnd,
    required String ringtone,
    required bool haptic,
    required bool headsUp,
    required String mapApp,
    required bool truckFilter,
    required bool autoNav,
    required bool autoDark,
  }) {
    volumePercent = volume;
    priorityRingtoneDnd = priorityDnd;
    selectedRingtone = ringtone;
    strongHapticVibration = haptic;
    lockscreenHeadsUp = headsUp;
    selectedMapApp = mapApp;
    heavyTruckRouteFilter = truckFilter;
    autoOpenNavigationAfterVerify = autoNav;
    autoDarkMapTheme = autoDark;
    notifyListeners();
  }

  void resetSoundAndMapDefaults() {
    volumePercent = 100;
    priorityRingtoneDnd = true;
    selectedRingtone = 'Sirine Logistik Nyaring (High Pitch - 98 dB)';
    strongHapticVibration = true;
    lockscreenHeadsUp = true;
    selectedMapApp = 'Google Maps';
    heavyTruckRouteFilter = true;
    autoOpenNavigationAfterVerify = true;
    autoDarkMapTheme = true;
    notifyListeners();
  }

  void updateSecurityPreferences({
    bool? biometric,
    bool? twoFactor,
    bool? autoLock,
  }) {
    if (biometric != null) biometricLock = biometric;
    if (twoFactor != null) twoFactorDispatch = twoFactor;
    if (autoLock != null) autoLockWhileMoving = autoLock;
    notifyListeners();
  }

  void signOutOtherDevices() {
    otherDevicesSignedOut = true;
    notifyListeners();
  }

  void confirmSopCompliance() {
    lastSopConfirmedAt = DateTime.now();
    notifyListeners();
  }

  TechnicalIssueReport submitIssueReport({
    required String category,
    String? doReference,
    required String description,
    required int photoCount,
  }) {
    final report = TechnicalIssueReport(
      ticketId: 'TKT-261025-${100 + _issueReports.length}',
      category: category,
      doReference: doReference,
      description: description,
      createdAt: DateTime.now(),
      photoCount: photoCount,
    );
    _issueReports.insert(0, report);
    if (doReference != null && doReference.trim().isNotEmpty) {
      final doCode = doReference.split(' ').first.trim();
      SharedOrderStore.instance.reportIssue(
        orderNumber: doCode,
        category: category,
        description: description,
      );
    }
    notifyListeners();
    return report;
  }

  static String formatRupiah(int amount) {
    final str = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final reversedIndex = str.length - 1 - i;
      buffer.write(str[i]);
      if (reversedIndex > 0 && reversedIndex % 3 == 0) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString()}';
  }
}
