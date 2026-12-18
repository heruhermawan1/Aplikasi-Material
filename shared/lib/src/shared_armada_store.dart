import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Status kesiapan armada/kurir yang disinkronkan antara Admin & Kurir.
class SharedDriverStatus {
  final String driverId;
  final String name;
  final String phone;
  final String plateNumber;
  final String vehicle;
  final bool readyForDispatch;
  final String status; // Standby | Kirim | Servis | Off
  final String? activeDoNumber;
  final DateTime updatedAt;

  const SharedDriverStatus({
    required this.driverId,
    required this.name,
    required this.phone,
    required this.plateNumber,
    required this.vehicle,
    this.readyForDispatch = true,
    this.status = 'Standby',
    this.activeDoNumber,
    required this.updatedAt,
  });

  Map<String, dynamic> toFirestore() => {
        'driverId': driverId,
        'name': name,
        'phone': phone,
        'plateNumber': plateNumber,
        'vehicle': vehicle,
        'readyForDispatch': readyForDispatch,
        'status': status,
        'activeDoNumber': activeDoNumber,
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory SharedDriverStatus.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final updated = data['updatedAt'];
    return SharedDriverStatus(
      driverId: (data['driverId'] ?? doc.id).toString(),
      name: (data['name'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      plateNumber: (data['plateNumber'] ?? '').toString(),
      vehicle: (data['vehicle'] ?? '').toString(),
      readyForDispatch: data['readyForDispatch'] as bool? ?? true,
      status: (data['status'] ?? 'Standby').toString(),
      activeDoNumber: data['activeDoNumber']?.toString(),
      updatedAt: updated is Timestamp ? updated.toDate() : DateTime.now(),
    );
  }
}

/// Store status armada & kurir secara real-time antara Admin dan Kurir.
class SharedArmadaStore extends ChangeNotifier {
  SharedArmadaStore._();
  static final SharedArmadaStore instance = SharedArmadaStore._();

  final Map<String, SharedDriverStatus> _drivers = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _firebaseAvailable = false;

  List<SharedDriverStatus> get drivers =>
      List.unmodifiable(_drivers.values.toList());

  SharedDriverStatus? findByPlateOrId(String key) {
    if (_drivers.containsKey(key)) return _drivers[key];
    for (final d in _drivers.values) {
      if (d.plateNumber == key || d.name == key) return d;
    }
    return null;
  }

  Future<void> initialize() async {
    if (_subscription != null) return;
    try {
      _subscription = FirebaseFirestore.instance
          .collection('shared_armada')
          .snapshots()
          .listen(
        (snapshot) {
          _firebaseAvailable = true;
          _drivers.clear();
          for (final doc in snapshot.docs) {
            final item = SharedDriverStatus.fromFirestore(doc);
            _drivers[item.driverId] = item;
          }
          notifyListeners();
        },
        onError: (_) {
          _firebaseAvailable = false;
        },
      );
      _firebaseAvailable = true;
    } catch (_) {
      _subscription = null;
      _firebaseAvailable = false;
    }
  }

  Future<void> disposeSync() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> updateDriverStatus(SharedDriverStatus driver) async {
    _drivers[driver.driverId] = driver;
    notifyListeners();

    if (!_firebaseAvailable) return;
    try {
      await FirebaseFirestore.instance
          .collection('shared_armada')
          .doc(driver.driverId)
          .set(driver.toFirestore(), SetOptions(merge: true));
    } catch (_) {
      // Tetap tersimpan lokal jika offline
    }
  }
}
