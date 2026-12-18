import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shared_order.dart';

/// Singleton store pesanan terpadu untuk User, Admin, dan Kurir.
/// Sinkron real-time melalui Cloud Firestore collection `shared_orders`,
/// dengan fallback lokal apabila offline / Firebase belum siap.
class SharedOrderStore extends ChangeNotifier {
  SharedOrderStore._();
  static final SharedOrderStore instance = SharedOrderStore._();

  final List<SharedOrder> _orders = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  bool _firebaseAvailable = false;

  bool get isFirebaseAvailable => _firebaseAvailable;
  List<SharedOrder> get orders => List.unmodifiable(_orders);

  Future<void> initialize() async {
    if (_subscription != null) return;
    try {
      _subscription = FirebaseFirestore.instance
          .collection('shared_orders')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          _firebaseAvailable = true;
          _orders
            ..clear()
            ..addAll(snapshot.docs.map(SharedOrder.fromFirestore));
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

  SharedOrder? findByOrderNumber(String orderNumber) {
    final clean = orderNumber.replaceAll('#', '').trim();
    for (final o in _orders) {
      if (o.orderNumber == clean ||
          o.doNumber.replaceAll('#', '') == clean ||
          o.id == clean) {
        return o;
      }
    }
    return null;
  }

  static String _nowLabel() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';
  }

  Future<void> _save(SharedOrder order) async {
    final idx = _orders.indexWhere((o) => o.id == order.id);
    if (idx >= 0) {
      _orders[idx] = order;
    } else {
      _orders.insert(0, order);
    }
    notifyListeners();

    if (_subscription == null) {
      await initialize();
    }
    try {
      await FirebaseFirestore.instance
          .collection('shared_orders')
          .doc(order.id)
          .set(order.toFirestore(), SetOptions(merge: true));
      _firebaseAvailable = true;
    } catch (_) {
      // Tetap tersimpan lokal jika koneksi bermasalah
    }
  }

  /// Dipanggil oleh User saat checkout atau Admin saat membuat transaksi POS.
  Future<SharedOrder> createOrder(SharedOrder order) async {
    final initialTimeline = order.timeline.isNotEmpty
        ? order.timeline
        : [
            SharedOrderStep(
              title: 'Pesanan Dibuat',
              subtitle:
                  'Order ${order.orderNumber} diterima sistem (${order.paymentMethod})',
              timeLabel: _nowLabel(),
              isCompleted: true,
            ),
            const SharedOrderStep(
              title: 'Menunggu Konfirmasi Admin',
              subtitle: 'Admin toko sedang memverifikasi pesanan & menyiapkan armada',
              timeLabel: 'Proses',
              isCurrent: true,
            ),
            const SharedOrderStep(
              title: 'Pengiriman oleh Kurir',
              subtitle: 'Menunggu penugasan kurir & muat barang',
              timeLabel: 'Berikutnya',
            ),
            const SharedOrderStep(
              title: 'Selesai & Bukti POD',
              subtitle: 'Serah terima material di lokasi tujuan',
              timeLabel: 'Berikutnya',
            ),
          ];

    final created = order.copyWith(timeline: initialTimeline);
    await _save(created);
    return created;
  }

  /// Dipanggil oleh Admin untuk mengubah status pesanan.
  Future<void> updateStatus(
    String orderNumber,
    String newStatus, {
    String? note,
  }) async {
    final existing = findByOrderNumber(orderNumber);
    if (existing == null) return;

    final updatedTimeline = List<SharedOrderStep>.from(existing.timeline);
    if (newStatus == 'Diproses') {
      updatedTimeline.add(
        SharedOrderStep(
          title: 'Diverifikasi Admin Toko',
          subtitle: note ?? 'Pesanan sedang disiapkan di gudang',
          timeLabel: _nowLabel(),
          isCompleted: true,
        ),
      );
    } else if (newStatus == 'Siap Muat') {
      updatedTimeline.add(
        SharedOrderStep(
          title: 'Siap Muat di Gudang',
          subtitle: note ?? 'Pesanan siap dimuat & menunggu penugasan kurir',
          timeLabel: _nowLabel(),
          isCurrent: true,
        ),
      );
    } else if (newStatus == 'Dikirim' || newStatus == 'Dalam Rute') {
      updatedTimeline.add(
        SharedOrderStep(
          title: 'Dalam Pengiriman',
          subtitle: note ?? 'Kurir sedang mengantar pesanan ke lokasi tujuan',
          timeLabel: _nowLabel(),
          isCurrent: true,
        ),
      );
    } else if (newStatus == 'Selesai') {
      updatedTimeline.add(
        SharedOrderStep(
          title: 'Pesanan Selesai',
          subtitle: note ?? 'Dikonfirmasi selesai',
          timeLabel: _nowLabel(),
          isCompleted: true,
        ),
      );
    } else if (newStatus == 'Batal') {
      updatedTimeline.add(
        SharedOrderStep(
          title: 'Pesanan Dibatalkan',
          subtitle: note ?? 'Pesanan dibatalkan',
          timeLabel: _nowLabel(),
          isCompleted: true,
        ),
      );
    }

    await _save(
      existing.copyWith(
        status: newStatus,
        timeline: updatedTimeline,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Dipanggil oleh Admin saat menugaskan armada/kurir ke pesanan.
  /// Status langsung menjadi `Siap Muat` agar muncul di aplikasi Kurir.
  Future<void> assignCourier({
    required String orderNumber,
    required String armadaName,
    required String plateNumber,
    required String driverName,
    required String driverPhone,
    String? driverId,
  }) async {
    final existing = findByOrderNumber(orderNumber);
    if (existing == null) return;

    final timeline = [
      SharedOrderStep(
        title: 'Pesanan Dibuat',
        subtitle: 'Order ${existing.orderNumber} diterima sistem',
        timeLabel: _nowLabel(),
        isCompleted: true,
      ),
      SharedOrderStep(
        title: 'Ditugaskan ke $driverName ($plateNumber)',
        subtitle: 'Armada $armadaName siap memuat barang di gudang',
        timeLabel: _nowLabel(),
        isCompleted: true,
      ),
      const SharedOrderStep(
        title: 'Pemuatan & Verifikasi Kurir',
        subtitle: 'Menunggu kurir verifikasi muatan di halaman toko',
        timeLabel: 'Sekarang',
        isCurrent: true,
      ),
      const SharedOrderStep(
        title: 'Pengantaran & Bukti POD',
        subtitle: 'Foto serah terima material di lokasi tujuan',
        timeLabel: 'Berikutnya',
      ),
    ];

    await _save(
      existing.copyWith(
        status: 'Siap Muat',
        assignedArmada: armadaName,
        assignedPlate: plateNumber,
        assignedDriverId: driverId,
        assignedDriverName: driverName,
        assignedDriverPhone: driverPhone,
        timeline: timeline,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Dipanggil oleh Kurir setelah verifikasi muatan & berangkat mengantar.
  Future<void> markDepartedByCourier(
    String orderNumber, {
    String? constraintNote,
  }) async {
    final existing = findByOrderNumber(orderNumber);
    if (existing == null) return;

    final driverLabel = existing.assignedDriverName ?? 'Kurir';
    final timeline = [
      SharedOrderStep(
        title: 'Pesanan & Armada Dikonfirmasi',
        subtitle: 'Armada ${existing.assignedArmada ?? "Toko"} ($driverLabel)',
        timeLabel: _nowLabel(),
        isCompleted: true,
      ),
      SharedOrderStep(
        title: 'Muatan Terverifikasi & Berangkat',
        subtitle: constraintNote?.isNotEmpty == true
            ? constraintNote!
            : 'Material sudah dimuat & terikat aman',
        timeLabel: _nowLabel(),
        isCompleted: true,
      ),
      SharedOrderStep(
        title: 'Dalam Perjalanan ke Tujuan',
        subtitle: 'Menuju ${existing.customerAddress}',
        timeLabel: 'Sekarang',
        isCurrent: true,
      ),
      const SharedOrderStep(
        title: 'Serah Terima & Bukti POD',
        subtitle: 'Foto dokumentasi & tanda tangan penerima',
        timeLabel: 'Berikutnya',
      ),
    ];

    await _save(
      existing.copyWith(
        status: 'Dalam Rute',
        timeline: timeline,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Dipanggil oleh Kurir saat mengirim Bukti Serah Terima (POD).
  Future<void> markCompletedWithPod({
    required String orderNumber,
    required String recipientName,
    required String recipientRole,
    String? note,
  }) async {
    final existing = findByOrderNumber(orderNumber);
    if (existing == null) return;

    final timeline = [
      ...existing.timeline.where((s) => s.isCompleted),
      SharedOrderStep(
        title: 'Diterima oleh $recipientName ($recipientRole)',
        subtitle: note?.isNotEmpty == true
            ? note!
            : 'Bukti POD & tanda tangan digital terverifikasi',
        timeLabel: _nowLabel(),
        isCompleted: true,
      ),
    ];

    await _save(
      existing.copyWith(
        status: 'Selesai',
        podRecipientName: recipientName,
        podRecipientRole: recipientRole,
        podNote: note,
        timeline: timeline,
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Dipanggil oleh Kurir saat melaporkan kendala pengiriman.
  Future<void> reportIssue({
    required String orderNumber,
    required String category,
    required String description,
  }) async {
    final existing = findByOrderNumber(orderNumber);
    if (existing == null) return;

    final timeline = [
      ...existing.timeline,
      SharedOrderStep(
        title: 'Kendala Dilaporkan: $category',
        subtitle: description,
        timeLabel: _nowLabel(),
        isCurrent: true,
      ),
    ];

    await _save(
      existing.copyWith(
        status: 'Kendala',
        issueNote: '$category: $description',
        timeline: timeline,
        updatedAt: DateTime.now(),
      ),
    );
  }
}
