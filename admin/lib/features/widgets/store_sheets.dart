import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/admin_provider.dart';
import '../../core/theme/admin_theme.dart';
import 'action_sheets.dart';

// ── Edit profil toko ──────────────────────────────────────────────────────────
Future<void> showEditStoreProfileDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  final nameCtrl = TextEditingController(text: admin.storeName);
  final ownerCtrl = TextEditingController(text: admin.storeOwner);
  final waCtrl = TextEditingController(text: admin.storeWhatsapp);

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Edit Profil Toko', style: TextStyle(fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameCtrl,
            decoration: sheetInput(hint: 'Nama toko'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: ownerCtrl,
            decoration: sheetInput(hint: 'Nama pemilik'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: waCtrl,
            decoration: sheetInput(hint: 'Nomor WhatsApp'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kOrange),
          onPressed: () {
            context.read<AdminProvider>().updateStoreProfile(
              name: nameCtrl.text,
              owner: ownerCtrl.text,
              whatsapp: waCtrl.text,
            );
            Navigator.pop(ctx);
            snack(ctx, 'Profil toko diperbarui');
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

// ── Atur jam operasional ──────────────────────────────────────────────────────
Future<void> showEditJamDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  TimeOfDay buka = TimeOfDay(
    hour: int.parse(admin.jamBuka.split(':')[0]),
    minute: int.parse(admin.jamBuka.split(':')[1]),
  );
  TimeOfDay tutup = TimeOfDay(
    hour: int.parse(admin.jamTutup.split(':')[0]),
    minute: int.parse(admin.jamTutup.split(':')[1]),
  );
  bool setiapHari = admin.bukaSetiapHari;

  await openSheet(
    context,
    title: 'Atur Jam Operasional Depo',
    icon: Icons.schedule_rounded,
    color: kGreen,
    child: StatefulBuilder(
      builder: (context, setSheetState) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: buka,
                    );
                    if (t != null) setSheetState(() => buka = t);
                  },
                  icon: const Icon(Icons.login_rounded, size: 16),
                  label: Text('Buka: ${_fmtTime(buka)}'),
                  style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: tutup,
                    );
                    if (t != null) setSheetState(() => tutup = t);
                  },
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: Text('Tutup: ${_fmtTime(tutup)}'),
                  style: ElevatedButton.styleFrom(backgroundColor: kRed),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Buka juga hari Minggu & libur',
              style: TextStyle(fontSize: 13),
            ),
            value: setiapHari,
            onChanged: (v) => setSheetState(() => setiapHari = v),
            activeThumbColor: kGreen,
          ),
          primaryBtn('Simpan Jam Operasional', () {
            context.read<AdminProvider>().setJamOperasional(
              _fmtTime(buka),
              _fmtTime(tutup),
              setiapHari,
            );
            Navigator.pop(context);
            snack(
              context,
              'Jam operasional disimpan: ${_fmtTime(buka)} – ${_fmtTime(tutup)} WIB',
            );
          }, color: kGreen),
        ],
      ),
    ),
  );
}

String _fmtTime(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

// ── Geofence radius ──────────────────────────────────────────────────────────
Future<void> showGeofenceDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  int radius = admin.geofenceRadiusKm;

  await openSheet(
    context,
    title: 'Radius Geofence Armada',
    icon: Icons.radar_rounded,
    color: kBlue,
    child: StatefulBuilder(
      builder: (context, setSheetState) => Column(
        children: [
          Text(
            'Armada hanya boleh aktif menerima order pengiriman di dalam radius ini dari depo.',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [3, 5, 8, 10, 15]
                .map(
                  (km) => GestureDetector(
                    onTap: () => setSheetState(() => radius = km),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: radius == km ? kBlue : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: radius == km ? kBlue : kBorder,
                        ),
                      ),
                      child: Text(
                        '$km km',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: radius == km
                              ? Colors.white
                              : AdminTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          primaryBtn('Terapkan Radius', () {
            context.read<AdminProvider>().setGeofenceRadius(radius);
            Navigator.pop(context);
            snack(context, 'Radius geofence diatur menjadi $radius km');
          }, color: kBlue),
        ],
      ),
    ),
  );
}

// ── WhatsApp depo ─────────────────────────────────────────────────────────────
Future<void> showWhatsappDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();

  await openSheet(
    context,
    title: 'WhatsApp CS Depo',
    icon: Icons.chat_rounded,
    color: kGreen,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          admin.storeWhatsapp,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AdminTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Nomor ini tampil di aplikasi pembeli untuk chat layanan pelanggan dan nego harga grosir.',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        primaryBtn('Salin Nomor WhatsApp', () {
          Navigator.pop(context);
          copyText(context, admin.storeWhatsapp, 'Nomor WhatsApp');
        }, color: kGreen),
      ],
    ),
  );
}

// ── Tambah rekening ───────────────────────────────────────────────────────────
Future<void> showAddRekeningDialog(BuildContext context) async {
  final bankCtrl = TextEditingController();
  final noCtrl = TextEditingController();
  final anCtrl = TextEditingController();

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Tambah Rekening', style: TextStyle(fontSize: 16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: bankCtrl,
            decoration: sheetInput(hint: 'Nama bank (cth: BNI)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noCtrl,
            decoration: sheetInput(hint: 'Nomor rekening'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: anCtrl,
            decoration: sheetInput(hint: 'Atas nama'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kGreen),
          onPressed: () {
            if (bankCtrl.text.trim().isEmpty || noCtrl.text.trim().isEmpty) {
              snack(ctx, 'Nama bank dan nomor rekening wajib diisi');
              return;
            }
            context.read<AdminProvider>().addRekening(
              bankCtrl.text.trim(),
              noCtrl.text.trim(),
              anCtrl.text.trim().isEmpty ? '-' : anCtrl.text.trim(),
            );
            Navigator.pop(ctx);
            snack(
              ctx,
              'Rekening ${bankCtrl.text.trim().toUpperCase()} ditambahkan',
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

// ── Manajemen staf ───────────────────────────────────────────────────────────
Future<void> showStaffSheet(BuildContext context) async {
  final nameCtrl = TextEditingController();
  String role = 'Kasir';

  await openSheet(
    context,
    title: 'Manajemen Staf & Kasir Depo',
    icon: Icons.people_outline_rounded,
    color: kBlue,
    child: Consumer<AdminProvider>(
      builder: (context, admin, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...admin.staff.map(
            (s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: const Color(0xFFF3F4F6),
                    child: Text(
                      s.name.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${s.name}\n${s.role} · ${s.phone}',
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: kGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Aktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: kGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 24, color: Color(0xFFF3F4F6)),
          fieldLabel('Tambah Staf Baru'),
          TextField(
            controller: nameCtrl,
            decoration: sheetInput(hint: 'Nama staf'),
          ),
          const SizedBox(height: 10),
          StatefulBuilder(
            builder: (context, setSheetState) =>
                DropdownButtonFormField<String>(
                  initialValue: role,
                  items: const [
                    DropdownMenuItem(value: 'Kasir', child: Text('Kasir')),
                    DropdownMenuItem(
                      value: 'Logistik',
                      child: Text('Logistik'),
                    ),
                    DropdownMenuItem(value: 'Manajer', child: Text('Manajer')),
                  ],
                  onChanged: (v) => setSheetState(() => role = v ?? role),
                  decoration: sheetInput(),
                ),
          ),
          const SizedBox(height: 14),
          primaryBtn('Tambah Staf', () {
            if (nameCtrl.text.trim().isEmpty) {
              snack(context, 'Nama staf wajib diisi');
              return;
            }
            context.read<AdminProvider>().addStaff(nameCtrl.text.trim(), role);
            snack(context, 'Staf ${nameCtrl.text.trim()} ditambahkan');
            nameCtrl.clear();
          }, color: kBlue),
        ],
      ),
    ),
  );
}

// ── PIN otorisasi ────────────────────────────────────────────────────────────
Future<void> showPinDialog(BuildContext context) async {
  final pinCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  await openSheet(
    context,
    title: 'PIN Otorisasi & Keamanan',
    icon: Icons.shield_outlined,
    color: kAmber,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PIN dipakai kasir untuk otorisasi refund, pembatalan pesanan, dan klaim bon. '
          'PIN saat ini: ${context.read<AdminProvider>().pinOtorisasi.isEmpty ? '(belum diatur)' : 'sudah aktif'}',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        const SizedBox(height: 14),
        fieldLabel('PIN Baru (6 digit)'),
        TextField(
          controller: pinCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: sheetInput(hint: '******'),
        ),
        const SizedBox(height: 10),
        fieldLabel('Ulangi PIN'),
        TextField(
          controller: confirmCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          obscureText: true,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: sheetInput(hint: '******'),
        ),
        const SizedBox(height: 16),
        primaryBtn('Simpan PIN', () {
          final pin = pinCtrl.text.trim();
          if (pin.length != 6) {
            snack(context, 'PIN harus 6 digit');
            return;
          }
          if (pin != confirmCtrl.text.trim()) {
            snack(context, 'Konfirmasi PIN tidak cocok');
            return;
          }
          context.read<AdminProvider>().setPinOtorisasi(pin);
          Navigator.pop(context);
          snack(context, 'PIN otorisasi berhasil disimpan');
        }, color: kAmber),
      ],
    ),
  );
}

// ── Ekspor / cadangkan / audit ────────────────────────────────────────────────
Future<void> showExportDataDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  final buffer = StringBuffer()
    ..writeln('EKSPOR DATA TOKO – ${admin.storeName}')
    ..writeln(
      'Omzet aktif: ${fmtRp(admin.omzetTotal)} dari ${admin.transaksiCount} transaksi',
    )
    ..writeln('Total SKU aktif: ${admin.products.length}')
    ..writeln('Valuasi stok: ${fmtRp(admin.stockValuation)}')
    ..writeln('Total bon: ${fmtRp(admin.bonTotal)}')
    ..writeln('Pengeluaran tercatat: ${fmtRp(admin.expenseTotal)}')
    ..writeln('--- Produk ---');
  for (final p in admin.products) {
    buffer.writeln(
      '${p.sku} | ${p.name} | stok ${p.stok} ${p.unit} | ${fmtRp(p.harga)}',
    );
  }

  await openSheet(
    context,
    title: 'Ekspor Data Toko',
    icon: Icons.download_rounded,
    color: kBlue,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          buffer.toString(),
          style: TextStyle(fontSize: 11, color: Colors.grey[600], height: 1.5),
        ),
        const SizedBox(height: 14),
        primaryBtn('Salin Ringkasan ke Clipboard', () {
          Navigator.pop(context);
          copyText(context, buffer.toString(), 'Ringkasan data toko');
        }, color: kBlue),
      ],
    ),
  );
}

Future<void> showBackupDialog(BuildContext context) async {
  final admin = context.read<AdminProvider>();
  final text =
      'CADANGAN ${DateTime.now().toIso8601String().substring(0, 10)}\n'
      'Produk: ${admin.allProducts.length} entri · Pesanan: ${admin.orders.length} entri\n'
      'Staf: ${admin.staff.length} · Rekening: ${admin.rekenings.length} · Audit: ${admin.auditLog.length} entri';

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cadangkan Data', style: TextStyle(fontSize: 16)),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Tutup'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kGreen),
          onPressed: () {
            context.read<AdminProvider>().saveStoreSettings();
            Navigator.pop(ctx);
            copyText(ctx, text, 'Ringkasan cadangan');
          },
          child: const Text('Buat Cadangan'),
        ),
      ],
    ),
  );
}
