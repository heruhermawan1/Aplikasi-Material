import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/armada_driver.dart';
import '../../models/order.dart';
import '../../models/product.dart';
import '../../providers/admin_provider.dart';
import '../../providers/armada_provider.dart';
import '../../core/theme/admin_theme.dart';

// ── Konstanta & util bersama ─────────────────────────────────────────────────
const kGreen = Color(0xFF16A34A);
const kRed = Color(0xFFDC2626);
const kBlue = Color(0xFF2563EB);
const kAmber = Color(0xFFD97706);
const kOrange = Color(0xFFE85D04);
const kBorder = Color(0xFFE5E7EB);

String fmtRp(num v) {
  final s = v.toInt().toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}.',
  );
  return 'Rp $s';
}

void snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF111827),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}

Future<void> copyText(BuildContext context, String text, String label) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) snack(context, '$label disalin: $text');
}

// ── Bagian-bagian sheet umum ─────────────────────────────────────────────────
Widget sheetHeader(String title, IconData icon, Color color) {
  return Row(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AdminTheme.textPrimary,
          ),
        ),
      ),
    ],
  );
}

Widget fieldLabel(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AdminTheme.textPrimary,
    ),
  ),
);

InputDecoration sheetInput({String? hint}) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: kBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: kBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: AdminTheme.primary, width: 1.5),
  ),
);

Future<void> openSheet(
  BuildContext context, {
  required String title,
  required IconData icon,
  required Widget child,
  Color color = kOrange,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sheetHeader(title, icon, color),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    ),
  );
}

Widget primaryBtn(String label, VoidCallback onTap, {Color color = kOrange}) {
  return SizedBox(
    width: double.infinity,
    height: 46,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ),
  );
}

// ── Notifikasi ───────────────────────────────────────────────────────────────
Future<void> showNotificationsSheet(BuildContext context) async {
  await openSheet(
    context,
    title: 'Notifikasi Toko',
    icon: Icons.notifications_active_rounded,
    color: kAmber,
    child: Consumer<AdminProvider>(
      builder: (context, admin, _) => Column(
        children: [
          ...admin.notifications.map(
            (n) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: n.unread
                    ? const Color(0xFFFFF7ED)
                    : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    n.unread
                        ? Icons.notifications_rounded
                        : Icons.notifications_none_rounded,
                    size: 18,
                    color: n.unread ? kOrange : Colors.grey,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          n.body,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                        ),
                        Text(
                          n.time,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          primaryBtn('Tandai Semua Dibaca', () {
            context.read<AdminProvider>().markAllNotificationsRead();
            Navigator.pop(context);
            snack(context, 'Semua notifikasi ditandai dibaca');
          }, color: const Color(0xFF111827)),
        ],
      ),
    ),
  );
}

// ── Audit log ────────────────────────────────────────────────────────────────
Future<void> showAuditLogSheet(BuildContext context) async {
  await openSheet(
    context,
    title: 'Audit Log Aktivitas',
    icon: Icons.history_rounded,
    color: kBlue,
    child: Consumer<AdminProvider>(
      builder: (context, admin, _) => Column(
        children: admin.auditLog
            .map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.time,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: kBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.message,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    ),
  );
}

// ── Kasir POS ────────────────────────────────────────────────────────────────
Future<void> showPosSheet(BuildContext context) async {
  final customerCtrl = TextEditingController();
  final payCtrl = TextEditingController(text: 'Tunai');
  final qtyMap = <String, int>{};

  await openSheet(
    context,
    title: 'Kasir POS – Catat Penjualan',
    icon: Icons.point_of_sale_rounded,
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        final admin = context.read<AdminProvider>();
        double total = 0;
        final lines = <String>[];
        for (final p in admin.products) {
          final q = qtyMap[p.sku] ?? 0;
          if (q > 0) {
            total += q * p.harga;
            lines.add('$q ${p.unit} ${p.name}');
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            fieldLabel('Nama Pembeli'),
            TextField(
              controller: customerCtrl,
              decoration: sheetInput(hint: 'cth: Bpk. Hendro'),
            ),
            const SizedBox(height: 14),
            fieldLabel('Metode Pembayaran'),
            DropdownButtonFormField<String>(
              initialValue: 'Tunai',
              items: const [
                DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                DropdownMenuItem(
                  value: 'Transfer',
                  child: Text('Transfer Bank'),
                ),
                DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
              ],
              onChanged: (v) => payCtrl.text = v ?? 'Tunai',
              decoration: sheetInput(),
            ),
            const SizedBox(height: 14),
            fieldLabel('Pilih Material'),
            ...admin.products.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${p.name} · ${fmtRp(p.harga)}/${p.unit}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                    ),
                    _qtyBtn(Icons.remove_rounded, () {
                      setSheetState(
                        () => qtyMap[p.sku] = ((qtyMap[p.sku] ?? 0) - 1).clamp(
                          0,
                          9999,
                        ),
                      );
                    }),
                    SizedBox(
                      width: 34,
                      child: Center(
                        child: Text(
                          '${qtyMap[p.sku] ?? 0}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    _qtyBtn(Icons.add_rounded, () {
                      setSheetState(
                        () => qtyMap[p.sku] = (qtyMap[p.sku] ?? 0) + 1,
                      );
                    }),
                  ],
                ),
              ),
            ),
            const Divider(height: 20, color: Color(0xFFF3F4F6)),
            Row(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  fmtRp(total),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: kOrange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            primaryBtn('Simpan Transaksi', () {
              if (total <= 0) {
                snack(context, 'Pilih minimal 1 material');
                return;
              }
              final customer = customerCtrl.text.trim().isEmpty
                  ? 'Pembeli Umum'
                  : customerCtrl.text.trim();
              for (final e in qtyMap.entries) {
                if (e.value > 0) {
                  admin.adjustStock(e.key, -e.value, 'Penjualan POS');
                }
              }
              admin.addOrder(
                customer: customer,
                items: lines.join(', '),
                total: total,
                payment: payCtrl.text,
              );
              Navigator.pop(context);
              snack(context, 'Transaksi tersimpan · total ${fmtRp(total)}');
            }),
          ],
        );
      },
    ),
  );
}

Widget _qtyBtn(IconData icon, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Icon(icon, size: 16, color: AdminTheme.textPrimary),
    ),
  );
}

// ── Stok masuk dari supplier ─────────────────────────────────────────────────
Future<void> showStokMasukSheet(BuildContext context) async {
  final qtyCtrl = TextEditingController();
  String selectedSku = '';
  String supplier = 'PT Solusi Bangun Indonesia Tok';

  await openSheet(
    context,
    title: 'Stok Masuk dari Supplier',
    icon: Icons.inventory_2_outlined,
    color: kGreen,
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        final admin = context.read<AdminProvider>();
        selectedSku = admin.products.isNotEmpty
            ? (selectedSku.isEmpty ? admin.products.first.sku : selectedSku)
            : '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            fieldLabel('Material'),
            DropdownButtonFormField<String>(
              initialValue: selectedSku.isEmpty ? null : selectedSku,
              items: admin.products
                  .map(
                    (p) => DropdownMenuItem(
                      value: p.sku,
                      child: Text(
                        '${p.name} (sisa ${p.stok} ${p.unit})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) =>
                  setSheetState(() => selectedSku = v ?? selectedSku),
              decoration: sheetInput(),
            ),
            const SizedBox(height: 14),
            fieldLabel('Jumlah Masuk'),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: sheetInput(hint: 'cth: 100'),
            ),
            const SizedBox(height: 14),
            fieldLabel('Supplier'),
            DropdownButtonFormField<String>(
              initialValue: supplier,
              items: const [
                DropdownMenuItem(
                  value: 'PT Solusi Bangun Indonesia Tok',
                  child: Text('PT Solusi Bangun Indonesia'),
                ),
                DropdownMenuItem(
                  value: 'CV Maju Jaya Material',
                  child: Text('CV Maju Jaya Material'),
                ),
                DropdownMenuItem(
                  value: 'PT Semen Gresik Distributor',
                  child: Text('PT Semen Gresik Distributor'),
                ),
              ],
              onChanged: (v) => setSheetState(() => supplier = v ?? supplier),
              decoration: sheetInput(),
            ),
            const SizedBox(height: 16),
            primaryBtn('Catat Stok Masuk', () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (selectedSku.isEmpty || qty <= 0) {
                snack(context, 'Lengkapi material dan jumlah masuk');
                return;
              }
              context.read<AdminProvider>().adjustStock(
                selectedSku,
                qty,
                'Stok masuk $supplier',
              );
              Navigator.pop(context);
              snack(context, 'Stok masuk $qty unit dicatat');
            }, color: kGreen),
          ],
        );
      },
    ),
  );
}

// ── PO ke pabrik/supplier ────────────────────────────────────────────────────
Future<void> showPoSheet(BuildContext context, Product product) async {
  final qtyCtrl = TextEditingController();
  String supplier = 'PT Solusi Bangun Indonesia Tok';

  await openSheet(
    context,
    title: 'Buat Order PO – ${product.name}',
    icon: Icons.shopping_cart_outlined,
    color: const Color(0xFF111827),
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        final suggested = product.defisit > 0 ? product.defisit : 25;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sisa stok: ${product.stok} ${product.unit}'
              '${product.minBuffer != null ? ' · batas aman ${product.minBuffer} ${product.unit}' : ''}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 14),
            fieldLabel('Jumlah Order'),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: sheetInput(
                hint: 'Rekomendasi: $suggested ${product.unit}',
              ),
            ),
            const SizedBox(height: 14),
            fieldLabel('Supplier / Pabrik'),
            DropdownButtonFormField<String>(
              initialValue: supplier,
              items: const [
                DropdownMenuItem(
                  value: 'PT Solusi Bangun Indonesia Tok',
                  child: Text('PT Solusi Bangun Indonesia'),
                ),
                DropdownMenuItem(
                  value: 'CV Maju Jaya Material',
                  child: Text('CV Maju Jaya Material'),
                ),
                DropdownMenuItem(
                  value: 'PT Semen Gresik Distributor',
                  child: Text('PT Semen Gresik Distributor'),
                ),
              ],
              onChanged: (v) => setSheetState(() => supplier = v ?? supplier),
              decoration: sheetInput(),
            ),
            const SizedBox(height: 16),
            primaryBtn('Kirim Order PO', () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (qty <= 0) {
                snack(context, 'Isi jumlah order terlebih dahulu');
                return;
              }
              context.read<AdminProvider>().createPurchaseOrder(
                sku: product.sku,
                qty: qty,
                supplier: supplier,
              );
              Navigator.pop(context);
              snack(context, 'PO $qty ${product.unit} ke $supplier dibuat');
            }, color: const Color(0xFF111827)),
          ],
        );
      },
    ),
  );
}

// ── Sesuaikan stok (koreksi gudang) ─────────────────────────────────────────
Future<void> showAdjustStockSheet(BuildContext context, Product product) async {
  final qtyCtrl = TextEditingController();
  String tipe = 'Tambah';
  String alasan = 'Koreksi hasil hitung fisik';

  await openSheet(
    context,
    title: 'Sesuaikan Stok – ${product.name}',
    icon: Icons.edit_outlined,
    child: StatefulBuilder(
      builder: (context, setSheetState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stok sistem saat ini: ${product.stok} ${product.unit}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 14),
            fieldLabel('Jenis Penyesuaian'),
            Row(
              children: [
                _chip(
                  tipe == 'Tambah',
                  'Tambah',
                  () => setSheetState(() => tipe = 'Tambah'),
                ),
                const SizedBox(width: 8),
                _chip(
                  tipe == 'Kurang',
                  'Kurang',
                  () => setSheetState(() => tipe = 'Kurang'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            fieldLabel('Jumlah'),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: sheetInput(hint: 'cth: 10'),
            ),
            const SizedBox(height: 14),
            fieldLabel('Alasan'),
            DropdownButtonFormField<String>(
              initialValue: alasan,
              items: const [
                DropdownMenuItem(
                  value: 'Koreksi hasil hitung fisik',
                  child: Text('Koreksi hitung fisik'),
                ),
                DropdownMenuItem(
                  value: 'Barang rusak / pecah',
                  child: Text('Barang rusak / pecah'),
                ),
                DropdownMenuItem(
                  value: 'Selisih retur pelanggan',
                  child: Text('Selisih retur pelanggan'),
                ),
                DropdownMenuItem(
                  value: 'Mutasi antar gudang',
                  child: Text('Mutasi antar gudang'),
                ),
              ],
              onChanged: (v) => setSheetState(() => alasan = v ?? alasan),
              decoration: sheetInput(),
            ),
            const SizedBox(height: 16),
            primaryBtn('Simpan Penyesuaian', () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
              if (qty <= 0) {
                snack(context, 'Isi jumlah penyesuaian');
                return;
              }
              final delta = tipe == 'Tambah' ? qty : -qty;
              context.read<AdminProvider>().adjustStock(
                product.sku,
                delta,
                alasan,
              );
              Navigator.pop(context);
              snack(
                context,
                'Stok ${product.name} ${tipe == "Tambah" ? "bertambah" : "berkurang"} $qty ${product.unit}',
              );
            }),
          ],
        );
      },
    ),
  );
}

Widget _chip(bool active, String label, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: active ? kOrange : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: active ? kOrange : kBorder),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : AdminTheme.textSecondary,
        ),
      ),
    ),
  );
}

// ── Catat bon (hutang proyek) ───────────────────────────────────────────────
Future<void> showBonSheet(BuildContext context) async {
  final nameCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final dueCtrl = TextEditingController(text: '30 Des');

  await openSheet(
    context,
    title: 'Catat Bon Hutang Proyek',
    icon: Icons.receipt_long_outlined,
    color: const Color(0xFF111827),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('Nama Pelanggan / Mandor'),
        TextField(
          controller: nameCtrl,
          decoration: sheetInput(hint: 'cth: Mandor Hendro'),
        ),
        const SizedBox(height: 14),
        fieldLabel('Nominal Bon'),
        TextField(
          controller: amountCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: sheetInput(hint: 'cth: 2500000'),
        ),
        const SizedBox(height: 14),
        fieldLabel('Keterangan'),
        TextField(
          controller: noteCtrl,
          decoration: sheetInput(hint: 'cth: Bon semen proyek ruko'),
        ),
        const SizedBox(height: 14),
        fieldLabel('Jatuh Tempo'),
        TextField(
          controller: dueCtrl,
          decoration: sheetInput(hint: 'cth: 30 Des'),
        ),
        const SizedBox(height: 16),
        primaryBtn('Simpan Bon', () {
          final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
          if (nameCtrl.text.trim().isEmpty || amount <= 0) {
            snack(context, 'Nama dan nominal bon wajib diisi');
            return;
          }
          context.read<AdminProvider>().addBon(
            nameCtrl.text.trim(),
            amount,
            noteCtrl.text.trim().isEmpty ? '-' : noteCtrl.text.trim(),
            dueCtrl.text.trim(),
          );
          Navigator.pop(context);
          snack(
            context,
            'Bon ${nameCtrl.text.trim()} dicatat (${fmtRp(amount)})',
          );
        }, color: const Color(0xFF111827)),
      ],
    ),
  );
}

// ── Catat pengeluaran ────────────────────────────────────────────────────────
Future<void> showExpenseSheet(BuildContext context) async {
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  String kategori = 'BBM Armada';

  await openSheet(
    context,
    title: 'Catat Pengeluaran Operasional',
    icon: Icons.request_quote_outlined,
    color: kRed,
    child: StatefulBuilder(
      builder: (context, setSheetState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Kategori'),
          DropdownButtonFormField<String>(
            initialValue: kategori,
            items: const [
              DropdownMenuItem(value: 'BBM Armada', child: Text('BBM Armada')),
              DropdownMenuItem(
                value: 'Kuli Muat/Bongkar',
                child: Text('Kuli Muat/Bongkar'),
              ),
              DropdownMenuItem(
                value: 'Perbaikan Armada',
                child: Text('Perbaikan Armada'),
              ),
              DropdownMenuItem(
                value: 'Listrik & Air Depo',
                child: Text('Listrik & Air Depo'),
              ),
              DropdownMenuItem(value: 'Lain-lain', child: Text('Lain-lain')),
            ],
            onChanged: (v) => setSheetState(() => kategori = v ?? kategori),
            decoration: sheetInput(),
          ),
          const SizedBox(height: 14),
          fieldLabel('Nominal'),
          TextField(
            controller: amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: sheetInput(hint: 'cth: 150000'),
          ),
          const SizedBox(height: 14),
          fieldLabel('Keterangan'),
          TextField(controller: noteCtrl, decoration: sheetInput()),
          const SizedBox(height: 16),
          primaryBtn('Simpan Pengeluaran', () {
            final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
            if (amount <= 0) {
              snack(context, 'Nominal pengeluaran wajib diisi');
              return;
            }
            context.read<AdminProvider>().addExpense(
              kategori,
              amount,
              noteCtrl.text.trim().isEmpty ? '-' : noteCtrl.text.trim(),
            );
            Navigator.pop(context);
            snack(context, 'Pengeluaran $kategori ${fmtRp(amount)} dicatat');
          }, color: kRed),
        ],
      ),
    ),
  );
}

// ── Surat jalan ───────────────────────────────────────────────────────────────
Future<void> showSuratJalanSheet(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  final kirim = admin.orders.where((o) => o.status != 'Batal').toList();
  String selected = kirim.isNotEmpty ? kirim.first.no : '';

  await openSheet(
    context,
    title: 'Cetak Surat Jalan Pengiriman',
    icon: Icons.description_outlined,
    color: const Color(0xFF7C3AED),
    child: StatefulBuilder(
      builder: (context, setSheetState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Pilih Pesanan'),
          DropdownButtonFormField<String>(
            initialValue: selected.isEmpty ? null : selected,
            items: kirim
                .map(
                  (o) => DropdownMenuItem(
                    value: o.no,
                    child: Text(
                      '${o.no} · ${o.customer}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setSheetState(() => selected = v ?? selected),
            decoration: sheetInput(),
          ),
          const SizedBox(height: 16),
          primaryBtn('Buat & Salin Surat Jalan', () {
            final o = context.read<AdminProvider>().findOrder(selected);
            if (o == null) {
              snack(context, 'Pilih pesanan terlebih dahulu');
              return;
            }
            final text =
                'SURAT JALAN – TOKO BANGUNAN TUNAS HARAPAN\n'
                'No Pesanan : ${o.no}\nPelanggan   : ${o.customer} (${o.customerDesc})\n'
                'Barang     : ${o.items}\nNilai       : ${fmtRp(o.total)}\n'
                'Armada      : ${o.armada ?? "-"}\nTujuan      : ${o.location}\n'
                'Tanggal     : ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}';
            context.read<AdminProvider>().recordSuratJalan(o.no);
            Navigator.pop(context);
            copyText(context, text, 'Surat jalan');
          }, color: const Color(0xFF7C3AED)),
        ],
      ),
    ),
  );
}

// ── Armada: lacak & hubungi ──────────────────────────────────────────────────
Future<void> showArmadaSheet(BuildContext context) async {
  await openSheet(
    context,
    title: 'Lacak Armada & Armada Aktif',
    icon: Icons.local_shipping_rounded,
    color: kBlue,
    child: Consumer<AdminProvider>(
      builder: (context, admin, _) => Column(
        children: [
          ...admin.armadas.map(
            (a) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${a.name} (${a.plate})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Supir: ${a.driver} · ${a.phone}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (a.status == 'Kirim' ? kBlue : kGreen).withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      a.status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: a.status == 'Kirim' ? kBlue : kGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      context.read<AdminProvider>().callDriver(a.plate);
                      Navigator.pop(context);
                      copyText(context, a.phone, 'Nomor supir ${a.name}');
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: kGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.phone_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Tugaskan kurir & armada ke pesanan ───────────────────────────────────────
Future<void> showAssignArmadaSheet(BuildContext context, String orderNo) async {
  final armadaProv = context.read<ArmadaProvider>();
  final drivers = armadaProv.drivers;
  DriverData? selectedDriver;

  await openSheet(
    context,
    title: 'Pilih Kurir Pengantar – $orderNo',
    icon: Icons.local_shipping_rounded,
    color: kOrange,
    child: StatefulBuilder(
      builder: (context, setSheetState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Pilih Kurir yang Mengantar'),
          ...drivers.map((d) {
            final isSelected = selectedDriver?.id == d.id;
            final statusLabel = switch (d.status) {
              DriverStatus.standby => 'Standby',
              DriverStatus.kirim => 'Sedang Kirim',
              DriverStatus.servis => 'Servis',
            };
            final statusColor = switch (d.status) {
              DriverStatus.standby => kGreen,
              DriverStatus.kirim => kBlue,
              DriverStatus.servis => kAmber,
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => setSheetState(() => selectedDriver = d),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFFF7ED)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? kOrange : kBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.person_outline_rounded,
                        size: 20,
                        color: isSelected ? kOrange : Colors.grey,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${d.name} · ${d.platNomor}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AdminTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${d.kendaraan} (${d.kapasitasMax})',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          primaryBtn('Tugaskan Kurir & Kirim', () {
            if (selectedDriver == null) {
              snack(context, 'Pilih kurir terlebih dahulu');
              return;
            }
            final d = selectedDriver!;
            context.read<AdminProvider>().assignCourierDriver(
              orderNo: orderNo,
              driverName: d.name,
              driverPhone: d.phone,
              vehicleName: d.kendaraan,
              plateNumber: d.platNomor,
              driverId: d.drv,
            );
            Navigator.pop(context);
            snack(
              context,
              '$orderNo ditugaskan ke kurir ${d.name} (${d.platNomor})',
            );
          }),
        ],
      ),
    ),
  );
}

// ── Lacak GPS pesanan ────────────────────────────────────────────────────────
Future<void> showTrackingDialog(BuildContext context, AdminOrder order) async {
  final stages = [
    ('Order diterima depo', true),
    ('Pembayaran terverifikasi', true),
    ('Barang dimuat di gudang', true),
    (
      'Armada dalam perjalanan',
      order.status == 'Dikirim' || order.status == 'Dalam Rute',
    ),
    ('Tiba di lokasi pelanggan', order.status == 'Selesai'),
  ];

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Lacak ${order.no}', style: const TextStyle(fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: stages
            .map(
              (s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      s.$2
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                      color: s.$2 ? kGreen : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.$1,
                        style: TextStyle(
                          fontSize: 12,
                          color: s.$2
                              ? AdminTheme.textPrimary
                              : Colors.grey[500],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

// ── Menu produk (titik tiga) ─────────────────────────────────────────────────
Future<void> showProductMenuSheet(BuildContext context, Product product) async {
  await openSheet(
    context,
    title: product.name,
    icon: Icons.more_horiz_rounded,
    color: const Color(0xFF111827),
    child: Column(
      children: [
        _menuTile(Icons.info_outline_rounded, 'Lihat Detail Produk', () {
          Navigator.pop(context);
          showProductDetailSheet(context, product);
        }),
        _menuTile(Icons.sell_outlined, 'Ubah Harga Jual', () {
          Navigator.pop(context);
          showEditPriceDialog(context, product);
        }),
        _menuTile(Icons.edit_outlined, 'Sesuaikan Stok', () {
          Navigator.pop(context);
          showAdjustStockSheet(context, product);
        }),
        _menuTile(Icons.shopping_cart_outlined, 'Buat Order PO', () {
          Navigator.pop(context);
          showPoSheet(context, product);
        }),
        _menuTile(Icons.delete_outline_rounded, 'Nonaktifkan Produk', () {
          Navigator.pop(context);
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Nonaktifkan produk?'),
              content: Text(
                '${product.name} akan disembunyikan dari katalog aktif. Data tetap tersimpan dan bisa diaktifkan kembali.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kRed),
                  onPressed: () {
                    context.read<AdminProvider>().deactivateProduct(
                      product.sku,
                    );
                    Navigator.pop(ctx);
                    snack(context, 'Produk dinonaktifkan dari katalog');
                  },
                  child: const Text('Nonaktifkan'),
                ),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

Widget _menuTile(IconData icon, String label, VoidCallback onTap) {
  return ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, size: 20, color: AdminTheme.textPrimary),
    title: Text(
      label,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
    trailing: const Icon(Icons.chevron_right_rounded, size: 18),
    onTap: onTap,
  );
}

// ── Detail produk ─────────────────────────────────────────────────────────────
Future<void> showProductDetailSheet(BuildContext context, Product p) async {
  await openSheet(
    context,
    title: 'Detail Material',
    icon: Icons.inventory_2_outlined,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailRow('Nama', p.name),
        _detailRow('SKU', p.sku),
        _detailRow('Kategori', p.kategori),
        _detailRow('Lokasi', p.gudang),
        _detailRow('Harga Jual', '${fmtRp(p.harga)} / ${p.unit}'),
        if (p.hargaGrosir != null)
          _detailRow(
            'Harga Grosir',
            '${fmtRp(p.hargaGrosir!)}${p.minGrosir != null ? ' (min ${p.minGrosir} ${p.unit})' : ''}',
          ),
        _detailRow(
          'Stok',
          '${p.stok} ${p.unit}${p.isKritis ? ' · KRITIS (defisit ${p.defisit})' : ''}',
        ),
        if (p.hargaRit != null)
          _detailRow('Harga Rit Truk', fmtRp(p.hargaRit!)),
        if (p.deskripsi != null) _detailRow('Deskripsi', p.deskripsi!),
      ],
    ),
  );
}

Widget _detailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Ubah harga ────────────────────────────────────────────────────────────────
Future<void> showEditPriceDialog(BuildContext context, Product product) async {
  final ctrl = TextEditingController(text: product.harga.toInt().toString());

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Ubah Harga Jual', style: TextStyle(fontSize: 16)),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: sheetInput(hint: 'Harga baru per ${product.unit}'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kOrange),
          onPressed: () {
            final harga = double.tryParse(ctrl.text.trim()) ?? 0;
            if (harga <= 0) {
              snack(context, 'Harga tidak valid');
              return;
            }
            context.read<AdminProvider>().updatePrice(product.sku, harga);
            Navigator.pop(ctx);
            snack(context, 'Harga ${product.name} diubah ke ${fmtRp(harga)}');
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

// ── Stok opname ───────────────────────────────────────────────────────────────
Future<void> showStokOpnameSheet(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  final ctrls = <String, TextEditingController>{};
  for (final p in admin.products) {
    ctrls[p.sku] = TextEditingController(text: p.stok.toString());
  }

  await openSheet(
    context,
    title: 'Stok Opname Gudang',
    icon: Icons.fact_check_outlined,
    color: const Color(0xFF111827),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hitung stok fisik tiap material lalu simpan. Sistem akan menyesuaikan selisihnya otomatis.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        ...admin.products.map(
          (p) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    '${p.name}\nSistem: ${p.stok} ${p.unit}',
                    style: const TextStyle(fontSize: 11, height: 1.4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: ctrls[p.sku],
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: sheetInput(hint: 'Fisik'),
                  ),
                ),
              ],
            ),
          ),
        ),
        primaryBtn('Simpan Hasil Opname', () {
          final prov = context.read<AdminProvider>();
          var changed = 0;
          for (final p in prov.products) {
            final fisik = int.tryParse(ctrls[p.sku]!.text.trim());
            if (fisik != null && fisik != p.stok) {
              prov.setStock(p.sku, fisik);
              changed++;
            }
          }
          Navigator.pop(context);
          snack(
            context,
            changed > 0
                ? 'Opname disimpan · $changed material disesuaikan'
                : 'Opname disimpan · tidak ada selisih',
          );
        }, color: const Color(0xFF111827)),
      ],
    ),
  );
}

// ── Scan barcode / SKU ───────────────────────────────────────────────────────
Future<void> showScanDialog(
  BuildContext context, {
  required void Function(String code) onApply,
}) async {
  final ctrl = TextEditingController();

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        'Scan Barcode / Cari SKU',
        style: TextStyle(fontSize: 16),
      ),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        decoration: sheetInput(hint: 'cth: SAK-TR-50'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kOrange),
          onPressed: () {
            Navigator.pop(ctx);
            onApply(ctrl.text.trim());
          },
          child: const Text('Terapkan'),
        ),
      ],
    ),
  );
}
