import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/admin_theme.dart';
import '../../models/product.dart';
import '../../providers/admin_provider.dart';
import '../widgets/action_sheets.dart';
import 'tambah_produk_screen.dart';

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key});
  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  String _search = '';
  String _selectedCat = 'Semua';
  int _sortMode = 0; // 0: default, 1: stok terendah, 2: harga tertinggi

  static const _green = Color(0xFF16A34A);
  static const _red = Color(0xFFDC2626);
  static const _orange = Color(0xFFE85D04);

  String _fmt(double v) => fmtRp(v);

  List<String> _categories(List<Product> all) {
    final kritis = all.where((p) => p.isKritis).length;
    final cats = all.map((p) => p.kategori).toSet().toList()..sort();
    return [
      'Semua (${all.length})',
      if (kritis > 0) 'Perlu Restok ($kritis)',
      ...cats,
    ];
  }

  List<Product> _filtered(List<Product> all) {
    final result = all.where((p) {
      final cat = _selectedCat;
      bool matchCat;
      if (cat.startsWith('Semua')) {
        matchCat = true;
      } else if (cat.startsWith('Perlu Restok')) {
        matchCat = p.isKritis;
      } else {
        matchCat = p.kategori == cat;
      }
      final matchSearch =
          _search.isEmpty ||
          p.name.toLowerCase().contains(_search.toLowerCase()) ||
          p.sku.toLowerCase().contains(_search.toLowerCase());
      return matchCat && matchSearch;
    }).toList();

    switch (_sortMode) {
      case 1:
        result.sort((a, b) => a.stok.compareTo(b.stok));
      case 2:
        result.sort((a, b) => b.harga.compareTo(a.harga));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final all = admin.products;
    final kritisCount = all.where((p) => p.isKritis).length;
    final cats = _categories(all);
    if (!_selectedCat.startsWith('Semua') &&
        !_selectedCat.startsWith('Perlu Restok') &&
        !cats.contains(_selectedCat)) {
      _selectedCat = cats.first;
    }
    final filtered = _filtered(all);
    final valuasi = admin.stockValuation;
    final valuasiLabel = valuasi >= 1000000
        ? 'Rp ${(valuasi / 1000000).toStringAsFixed(1)}M'
        : fmtRp(valuasi);

    return Column(
      children: [
        // ── Header ──────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _orange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    admin.storeName.isNotEmpty
                        ? admin.storeName.substring(0, 2).toUpperCase()
                        : 'TB',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin.storeName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Depo Utama • Jakarta Timur',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Bell
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: AdminTheme.textPrimary,
                      size: 22,
                    ),
                    onPressed: () => showNotificationsSheet(context),
                  ),
                  if (admin.unreadNotificationCount > 0)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: _red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              // Settings → urutkan
              IconButton(
                icon: const Icon(
                  Icons.tune_rounded,
                  color: AdminTheme.textPrimary,
                  size: 22,
                ),
                onPressed: () => _showSortSheet(context),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE5E7EB)),

        // ── Stats row ────────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: _statBox(
                  'TOTAL SKU',
                  '${all.length}',
                  'Item',
                  Colors.black,
                  null,
                ),
              ),
              Container(width: 1, height: 36, color: const Color(0xFFE5E7EB)),
              Expanded(
                child: _statBox(
                  'PERLU RESTOK',
                  '$kritisCount',
                  'Kritis',
                  kritisCount > 0 ? _red : _green,
                  _red,
                ),
              ),
              Container(width: 1, height: 36, color: const Color(0xFFE5E7EB)),
              Expanded(
                child: _statBox(
                  'VALUASI STOK',
                  valuasiLabel,
                  null,
                  Colors.black,
                  null,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE5E7EB)),

        // ── Search ───────────────────────────────────────────────────────
        Container(
          color: const Color(0xFFF9FAFB),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Cari material atau SKU (cth: SAK-TR)',
                    hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: Colors.grey[400],
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AdminTheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Scan button
              GestureDetector(
                onTap: () => showScanDialog(
                  context,
                  onApply: (code) {
                    if (code.isEmpty) return;
                    setState(() => _search = code);
                    final p = context.read<AdminProvider>().findBySku(code);
                    snack(
                      context,
                      p != null
                          ? 'Ditemukan: ${p.name} (stok ${p.stok} ${p.unit})'
                          : 'SKU "$code" tidak ada di katalog aktif',
                    );
                  },
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Scan',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Filter chip ───────────────────────────────────────────────────
        Container(
          color: const Color(0xFFF9FAFB),
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = cats[i];
              final active =
                  cat == _selectedCat ||
                  (i == 0 && _selectedCat.startsWith('Semua'));
              final isRestok = cat.startsWith('Perlu Restok');
              return GestureDetector(
                onTap: () => setState(() => _selectedCat = cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: active ? const Color(0xFF111827) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? const Color(0xFF111827)
                          : const Color(0xFFE5E7EB),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (isRestok)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: const BoxDecoration(
                            color: _red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Text(
                        cat,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
                              : AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // ── List produk ──────────────────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Produk tidak ditemukan',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                      if (_search.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => _search = ''),
                          child: const Text('Hapus pencarian'),
                        ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 100),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: Color(0xFFE5E7EB)),
                  itemBuilder: (_, i) => _buildProdCard(filtered[i]),
                ),
        ),

        // ── Bottom actions ────────────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TambahProdukScreen(),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    'Tambah Produk Baru${admin.draftCount > 0 ? ' (${admin.draftCount} draft)' : ''}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF111827),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => showStokOpnameSheet(context),
                icon: const Icon(Icons.fact_check_outlined, size: 16),
                label: const Text(
                  'Stok Opname',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFE5E7EB)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Sheet urutkan katalog ─────────────────────────────────────────────
  Future<void> _showSortSheet(BuildContext context) async {
    final labels = [
      'Urutan default (terbaru)',
      'Stok paling sedikit',
      'Harga tertinggi',
    ];

    await openSheet(
      context,
      title: 'Urutkan Katalog',
      icon: Icons.tune_rounded,
      color: const Color(0xFF111827),
      child: Column(
        children: List.generate(labels.length, (i) {
          final active = _sortMode == i;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              active
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: active ? _orange : Colors.grey,
            ),
            title: Text(labels[i], style: const TextStyle(fontSize: 13)),
            onTap: () {
              setState(() => _sortMode = i);
              Navigator.pop(context);
              snack(context, 'Katalog diurutkan: ${labels[i]}');
            },
          );
        }),
      ),
    );
  }

  // ── Placeholder gambar ──────────────────────────────────────────────────
  Widget _imgPlaceholder() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        size: 28,
        color: AdminTheme.textSecondary,
      ),
    );
  }

  // ── Stat box kecil di atas ───────────────────────────────────────────
  Widget _statBox(
    String label,
    String value,
    String? sub,
    Color valueColor,
    Color? subColor,
  ) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.grey[500],
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: valueColor,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      subColor?.withValues(alpha: 0.1) ??
                      const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  sub,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: subColor ?? Colors.grey[600],
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  // ── Kartu produk ────────────────────────────────────────────────────
  Widget _buildProdCard(Product p) {
    final kritis = p.isKritis;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto produk
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: p.imageBytes.isNotEmpty
                ? Image.memory(
                    p.imageBytes.first,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  )
                : p.imageUrl != null
                ? Image.asset(
                    p.imageUrl!,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => _imgPlaceholder(),
                  )
                : _imgPlaceholder(),
          ),
          const SizedBox(width: 12),

          // Info kiri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _fmt(p.harga),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '/ ${p.unit}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // SKU + Gudang
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'SKU: ${p.sku}',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ),
                    Text(
                      '  •  ${p.gudang}',
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    ),
                  ],
                ),
                const SizedBox(height: 3),

                if (p.hargaGrosir != null && p.grosirLabel != null)
                  Row(
                    children: [
                      Text(
                        '${p.grosirLabel}: ',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                      Text(
                        _fmt(p.hargaGrosir!),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      if (p.promoLabel != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            p.promoLabel!,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: _green,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                if (p.minBuffer != null && !kritis)
                  Text(
                    'Min. buffer: ${p.minBuffer} ${p.unit}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),

                if (p.orderSatuan != null)
                  Text(
                    '${p.orderSatuan}: ${_fmt(p.hargaRit!)}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),

                const SizedBox(height: 8),

                // Stok + tombol
                Row(
                  children: [
                    if (kritis) ...[
                      const Icon(Icons.circle, size: 8, color: _red),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Stok: ${p.stok} ${p.unit}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Order PO button
                      GestureDetector(
                        onTap: () => showPoSheet(context, p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 13,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Order PO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else if (p.isRit) ...[
                      const Icon(Icons.circle, size: 8, color: _green),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Stok Depo: ${p.stok} m³ (${p.stok ~/ 7} Rit)',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                      ),
                    ] else ...[
                      const Icon(Icons.circle, size: 8, color: _green),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Tersedia: ${p.stok} ${p.unit}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],

                    const Spacer(),

                    // Sesuaikan button
                    GestureDetector(
                      onTap: () => showAdjustStockSheet(context, p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Text(
                          'Sesuaikan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),

                    // 3-dot menu
                    GestureDetector(
                      onTap: () => showProductMenuSheet(context, p),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Icon(
                          Icons.more_vert_rounded,
                          size: 16,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
