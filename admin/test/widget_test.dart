import 'package:flutter_test/flutter_test.dart';

import 'package:matrial_admin/models/product.dart';
import 'package:matrial_admin/providers/admin_provider.dart';

void main() {
  test('AdminProvider menambah produk & menghitung stok kritis', () {
    final admin = AdminProvider();

    admin.addProduct(
      Product(
        name: 'Semen Uji 50kg',
        sku: 'TEST-SEM-50',
        gudang: 'Gudang A',
        unit: 'sak',
        harga: 70000,
        stok: 5,
        minBuffer: 20,
        kategori: 'Semen',
      ),
    );

    expect(admin.products.length, greaterThanOrEqualTo(6));
    expect(admin.skuExists('TEST-SEM-50'), isTrue);

    final kritis = admin.criticalProducts;
    expect(kritis.any((p) => p.sku == 'TEST-SEM-50'), isTrue);

    admin.adjustStock('TEST-SEM-50', 20, 'Uji stok masuk');
    expect(admin.findBySku('TEST-SEM-50')!.stok, 25);
    expect(admin.criticalProducts.any((p) => p.sku == 'TEST-SEM-50'), isFalse);
  });

  test('AdminProvider memproses pesanan dan omzet', () {
    final admin = AdminProvider();
    final awal = admin.omzetTotal;

    admin.addOrder(
      customer: 'Pembeli Uji',
      items: '2 sak semen',
      total: 140000,
    );

    expect(admin.orders.first.customer, 'Pembeli Uji');
    expect(admin.omzetTotal, awal + 140000);
    expect(admin.transaksiCount, greaterThanOrEqualTo(1));

    final no = admin.orders.first.no;
    admin.updateOrderStatus(no, 'Selesai');
    expect(admin.findOrder(no)!.status, 'Selesai');

    admin.updateOrderStatus(no, 'Batal');
    expect(admin.findOrder(no)!.status, 'Batal');
    expect(admin.omzetTotal, lessThan(awal + 140000));
  });
}
