import 'package:flutter/material.dart';
import 'package:matrial_shared/matrial_shared.dart';
import '../models/armada_driver.dart';

class ArmadaProvider extends ChangeNotifier {
  ArmadaProvider() {
    SharedArmadaStore.instance.addListener(_onSharedArmadaChanged);
  }

  void _onSharedArmadaChanged() {
    for (final s in SharedArmadaStore.instance.drivers) {
      final idx = _drivers.indexWhere(
        (d) => d.platNomor == s.plateNumber || d.drv == s.driverId,
      );
      if (idx >= 0) {
        _drivers[idx].status = switch (s.status) {
          'Kirim' => DriverStatus.kirim,
          'Servis' => DriverStatus.servis,
          _ => DriverStatus.standby,
        };
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    SharedArmadaStore.instance.removeListener(_onSharedArmadaChanged);
    super.dispose();
  }
  // ── Data driver (foto dari assets/drivers/<nama>.png) ────────────────────
  final List<DriverData> _drivers = [
    // ── Foto nyata tersedia ───────────────────────────────────────────────
    DriverData(
      id: 'd1',
      name: 'Rinto',
      platNomor: 'B 9042 KCA',
      kendaraan: 'Engkel 4 Roda · Isuzu Elf',
      phone: '0812-9876-0001',
      status: DriverStatus.standby,
      simClass: 'SIM B1',
      drv: 'DRV-042',
      ratingVal: 4.9,
      assetPath: 'assets/drivers/Rinto.jpg',
      lokasi: 'Dermaga Muat Gudang B',
      kapasitasMax: '4.0 Ton',
      kesiapan: 'Siap muat semen & material proyek',
      doNumber: null,
    ),
    DriverData(
      id: 'd2',
      name: 'Ropi',
      platNomor: 'B 6612 PQR',
      kendaraan: 'Motor Roda Tiga · Viar 200',
      phone: '0812-9876-0002',
      status: DriverStatus.standby,
      simClass: 'SIM C',
      drv: 'DRV-079',
      ratingVal: 4.8,
      assetPath: 'assets/drivers/Ropi.jpg',
      lokasi: 'Parkir Depo Depan',
      kapasitasMax: '0.5 Ton',
      kesiapan: 'Siap kirim cepat area sekitar toko',
      doNumber: null,
    ),
    DriverData(
      id: 'd3',
      name: 'Udin',
      platNomor: 'B 9481 TAB',
      kendaraan: 'Colt Diesel Double · 6 Roda',
      phone: '0812-9876-0003',
      status: DriverStatus.standby,
      simClass: 'SIM B1 UMUM',
      drv: 'DRV-016',
      ratingVal: 5.0,
      assetPath: 'assets/drivers/Udin.jpg',
      lokasi: 'Dermaga Muat Gudang A',
      kapasitasMax: '8.0 Ton (Gross)',
      kesiapan: 'Tersedia muatan tonase besar',
      doNumber: null,
    ),
    DriverData(
      id: 'd4',
      name: 'Dina',
      platNomor: 'B 3321 SKL',
      kendaraan: 'Pick-up · Suzuki Carry',
      phone: '0812-9876-0004',
      status: DriverStatus.standby,
      simClass: 'SIM A',
      drv: 'DRV-083',
      ratingVal: 4.8,
      assetPath: 'assets/drivers/Dina.jpg',
      lokasi: 'Parkir Depo Tengah',
      kapasitasMax: '1.0 Ton',
      kesiapan: 'Siap kirim material ringan & ritel',
      doNumber: null,
    ),
    DriverData(
      id: 'd5',
      name: 'Edi',
      platNomor: 'B 6161 TAB',
      kendaraan: 'GranMax Pick-up Bak Terbuka',
      phone: '0812-9876-0005',
      status: DriverStatus.standby,
      simClass: 'SIM B1',
      drv: 'DRV-012',
      ratingVal: 4.7,
      assetPath: 'assets/drivers/Edi.jpg',
      lokasi: 'Parkir Depo Belakang',
      kapasitasMax: '1.1 Ton',
      kesiapan: 'Siap kirim area kecil / ritel',
      doNumber: null,
    ),
    DriverData(
      id: 'd6',
      name: 'Majir',
      platNomor: 'B 7712 MND',
      kendaraan: 'Truk Canter Fuso',
      phone: '0812-9876-0006',
      status: DriverStatus.standby,
      simClass: 'SIM B2',
      drv: 'DRV-005',
      ratingVal: 4.6,
      assetPath: 'assets/drivers/Majir.jpg',
      lokasi: 'Gudang Besi Rak B',
      kapasitasMax: '5.0 Ton',
      kesiapan: 'Siap angkut besi & material berat',
      doNumber: null,
    ),
    DriverData(
      id: 'd7',
      name: 'Parmin',
      platNomor: 'B 6413 GH',
      kendaraan: 'Tossa Viar Roda Tiga',
      phone: '0812-9876-0007',
      status: DriverStatus.standby,
      simClass: 'SIM C',
      drv: 'DRV-033',
      ratingVal: 4.5,
      assetPath: 'assets/drivers/Parmin.jpg',
      lokasi: 'Parkir Depo Samping',
      kapasitasMax: '0.5 Ton',
      kesiapan: 'Siap kirim gang sempit & ritel',
      doNumber: null,
    ),
  ];

  String get lastUpdateLabel {
    final now = TimeOfDay.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} · ${_drivers.length * 10}dtk lalu';
  }

  List<DriverData> get drivers => List.unmodifiable(_drivers);

  void addDriver({
    required String name,
    required String platNomor,
    required String kendaraan,
    required String phone,
  }) {
    _drivers.add(
      DriverData(
        id: 'd${_drivers.length + 1}',
        name: name,
        platNomor: platNomor,
        kendaraan: kendaraan,
        phone: phone,
        status: DriverStatus.standby,
      ),
    );
    notifyListeners();
  }

  void setDriverStatus(String id, DriverStatus status) {
    final d = _drivers.firstWhere((x) => x.id == id);
    d.status = status;
    notifyListeners();
  }

  void callDriver(String id) {
    // Di sini bisa launch url tel:// bila plugin tersedia.
    notifyListeners();
  }
}
