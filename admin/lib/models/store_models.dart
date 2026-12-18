// Model pendukung operasional toko: armada, notifikasi, audit, PO, dsb.

class Armada {
  final String name;
  final String plate;
  final String driver;
  final String phone;
  String status; // Standby | Kirim

  Armada({
    required this.name,
    required this.plate,
    required this.driver,
    required this.phone,
    this.status = 'Standby',
  });
}

class StoreNotification {
  final String title;
  final String body;
  final String time;
  bool unread;

  StoreNotification({
    required this.title,
    required this.body,
    required this.time,
    this.unread = true,
  });
}

class AuditEntry {
  final String time;
  final String message;
  AuditEntry(this.time, this.message);
}

class PurchaseOrder {
  final String id;
  final String productName;
  final int qty;
  final String supplier;
  String status; // Menunggu Konfirmasi | Diterima

  PurchaseOrder({
    required this.id,
    required this.productName,
    required this.qty,
    required this.supplier,
    this.status = 'Menunggu Konfirmasi',
  });
}

class BonEntry {
  final String customer;
  final double amount;
  final String note;
  final String dueDate;
  BonEntry(this.customer, this.amount, this.note, this.dueDate);
}

class ExpenseEntry {
  final String category;
  final double amount;
  final String note;
  ExpenseEntry(this.category, this.amount, this.note);
}

class Rekening {
  final String bank;
  final String noRek;
  final String atasNama;
  bool active;

  Rekening({
    required this.bank,
    required this.noRek,
    required this.atasNama,
    this.active = true,
  });
}

class StaffMember {
  final String name;
  final String role; // Pemilik | Kasir | Logistik
  final String phone;
  StaffMember(this.name, this.role, this.phone);
}
