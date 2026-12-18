import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/app_provider.dart';
import '../../providers/mock_data.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/product_card.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int _selectedCat = 0;

  static const _green = Color(0xFF1A7A3C);
  static const _greenLight = Color(0xFFE8F5EE);

  // Kategori sidebar dengan icon lokal
  static const _cats = [
    _Cat('assets/images/icon_Semen.png', 'Semen &\nPondasi', 'Material Dasar'),
    _Cat('assets/images/Icon_Besi.png', 'Besi &\nBaja', 'Struktur'),
    _Cat('assets/images/Icon_Bata.png', 'Bata &\nRingan', 'Dinding'),
    _Cat('assets/images/Icon_Pipa.png', 'Pasir &\nBatu', 'Material Dasar'),
    _Cat('assets/images/Icon_Cat.png', 'Cat\nTembok', 'Cat'),
    _Cat('assets/images/Icon_Pipa.png', 'Pipa &\nSanitasi', 'Plumbing'),
    _Cat('assets/images/Icon_Keramik.png', 'Keramik\nLantai', 'Keramik'),
    _Cat('assets/images/Icon_Atap.png', 'Atap &\nPlafon', 'Atap'),
    _Cat('assets/images/Icon_Kayu.png', 'Alat\nProyek', 'Peralatan'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final selectedCat = _cats[_selectedCat];

    // Filter chips (subkategori)
    // key 'Cat' dan 'Keramik' adalah subCategory dari parent 'Finishing'
    // key lain adalah category utama
    final finishingSubKeys = {'Cat', 'Keramik'};
    final allSubCats = MockData.subCategories.where((s) {
      if (finishingSubKeys.contains(selectedCat.key)) {
        return s['parent'] == 'Finishing' &&
            (s['name'] as String).toLowerCase().contains(
              selectedCat.key == 'Cat' ? 'cat' : 'keramik',
            );
      }
      return s['parent'] == selectedCat.key;
    }).toList();

    // Produk berdasarkan kategori yang dipilih — gabungan MockData + produk baru admin
    final allProds = provider.allProducts;
    final products = allProds
        .where((p) {
          if (finishingSubKeys.contains(selectedCat.key)) {
            if (selectedCat.key == 'Cat') {
              return p.category == 'Finishing' && p.subCategory == 'Cat';
            } else {
              return p.category == 'Finishing' &&
                  (p.subCategory == 'Keramik' ||
                      p.subCategory.toLowerCase().contains('keramik') ||
                      p.subCategory.toLowerCase().contains('granit'));
            }
          }
          return p.category == selectedCat.key;
        })
        .take(6)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).padding.top + 8,
              16,
              10,
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/search'),
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: Color(0xFF9CA3AF),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Cari semen gresik, hebel, pasir...',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.camera_alt_outlined,
                            size: 18,
                            color: Color(0xFF9CA3AF),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _iconBtn(
                  Icons.chat_outlined,
                  () => Navigator.pushNamed(context, '/chat'),
                ),
                const SizedBox(width: 8),
                _iconBtn(
                  Icons.notifications_outlined,
                  () => Navigator.pushNamed(context, '/notifications'),
                ),
                const SizedBox(width: 8),
                _iconBtn(
                  Icons.shopping_cart_outlined,
                  () => Navigator.pushNamed(context, '/cart'),
                ),
              ],
            ),
          ),

          // ── Filter chips ─────────────────────────────────────
          Container(
            color: Colors.white,
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _cats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final sel = _selectedCat == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCat = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: sel ? _greenLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: sel ? _green : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _cats[i].label.replaceAll('\n', ' '),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                          color: sel ? _green : const Color(0xFF6B7280),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),

          // ── Body: sidebar + konten ───────────────────────────
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Sidebar kiri ─────────────────────────────
                Container(
                  width: 76,
                  color: Colors.white,
                  child: ListView.builder(
                    itemCount: _cats.length,
                    itemBuilder: (_, i) {
                      final cat = _cats[i];
                      final sel = _selectedCat == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCat = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 6,
                          ),
                          decoration: BoxDecoration(
                            color: sel ? _greenLight : Colors.transparent,
                            border: Border(
                              left: BorderSide(
                                color: sel ? _green : Colors.transparent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: Image.asset(
                                  cat.icon,
                                  fit: BoxFit.contain,
                                  color: sel ? _green : null,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.category_outlined,
                                    size: 24,
                                    color: sel
                                        ? _green
                                        : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                cat.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: sel
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: sel ? _green : const Color(0xFF6B7280),
                                  height: 1.3,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Konten kanan ─────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(0),
                    children: [
                      // Banner promo truk
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/promo'),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/images/Promo_Armada_Gratis_Ongkir_Truk.png',
                              width: double.infinity,
                              fit: BoxFit.fitWidth,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) =>
                                  _fallbackPromoBanner(),
                            ),
                          ),
                        ),
                      ),

                      // Subkategori pilihan
                      if (allSubCats.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 14, 10, 6),
                          child: Row(
                            children: [
                              Text(
                                'Subkategori Pilihan',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${allSubCats.length} Jenis',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () {},
                                child: const Text(
                                  'Lihat Semua >',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Grid 3 kolom
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 0.78,
                                ),
                            itemCount: allSubCats.take(6).length,
                            itemBuilder: (_, i) {
                              final sub = allSubCats[i];
                              // Cari produk untuk gambar thumbnail
                              final subProds = allProds
                                  .where((p) => p.subCategory == sub['name'])
                                  .toList();
                              final imgUrl = subProds.isNotEmpty
                                  ? subProds.first.imageUrl
                                  : '';
                              final minPrice = subProds.isNotEmpty
                                  ? subProds
                                        .map((p) => p.finalPrice)
                                        .reduce((a, b) => a < b ? a : b)
                                  : 0.0;

                              return GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/products',
                                  arguments: sub['name'],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: imgUrl.isEmpty
                                            ? Container(
                                                color: const Color(0xFFF3F4F6),
                                                child: const Icon(
                                                  Icons.inventory_2_outlined,
                                                  color: Color(0xFFCBD5E1),
                                                ),
                                              )
                                            : imgUrl.startsWith('assets/')
                                            ? Image.asset(
                                                imgUrl,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              )
                                            : Image.network(
                                                imgUrl,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                      color: const Color(
                                                        0xFFF3F4F6,
                                                      ),
                                                    ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      sub['name'] as String,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF111827),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (minPrice > 0)
                                      Text(
                                        'Mulai ${CurrencyFormatter.format(minPrice)}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF6B7280),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      // Rekomendasi Proyek Terlaris
                      if (products.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                          child: Row(
                            children: const [
                              Text(
                                'Rekomendasi Proyek Terlaris',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              Spacer(),
                              Text(
                                'Harga Grosir',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...products.map(
                          (p) => Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                            child: _productCard(p, provider, context),
                          ),
                        ),
                      ],

                      // Info jaminan mutu
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5EE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Icon(
                                Icons.verified_outlined,
                                size: 16,
                                color: _green,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Jaminan Mutu SNI: Faktur Pajak PPN 11% resmi untuk pelaporan PT/CV kontraktor tersedia otomatis.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF374151),
                                    height: 1.5,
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
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, size: 22, color: const Color(0xFF374151)),
    );
  }

  Widget _productCard(product, AppProvider provider, BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product-detail', arguments: product),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Gambar produk
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 70,
                height: 70,
                child: product.hasPhotoBytes
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          product.photoBytes.first,
                          fit: BoxFit.cover,
                        ),
                      )
                    : product.imageUrl.startsWith('assets/')
                    ? Image.asset(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.high,
                      )
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF3F4F6),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row
                  Wrap(
                    spacing: 4,
                    children: [
                      if (product.isBestseller)
                        _badge(
                          'Official Store',
                          const Color(0xFFE8F5EE),
                          _green,
                        ),
                      _badge(
                        product.stock > 50
                            ? 'Ready ${product.stock} ${product.unit}'
                            : 'Stok Terbatas',
                        const Color(0xFFFFF7ED),
                        const Color(0xFFEA580C),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.format(product.finalPrice),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _green,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 4),
                        Text(
                          CurrencyFormatter.format(product.price),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF9CA3AF),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            '-${product.discountPercent.toInt()}%',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ),
                      ],
                      Text(
                        ' /${product.unit}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: Color(0xFFFBBF24),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${product.rating}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      Text(
                        ' • Terjual ${product.reviewCount > 1000 ? '${(product.reviewCount / 1000).toStringAsFixed(1)}rb' : product.reviewCount}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => provider.addToCart(product),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: _green),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.add_rounded, size: 12, color: _green),
                              SizedBox(width: 3),
                              Text(
                                'Keranjang',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: _green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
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
      ),
    );
  }

  Widget _badge(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget _fallbackPromoBanner() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(
            Icons.local_shipping_rounded,
            color: Colors.white,
            size: 32,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Gratis Ongkir Truk s/d',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Khusus belanja proyek min. Rp2,5 jt',
                  style: TextStyle(color: Colors.white70, fontSize: 10),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'Klaim',
              style: TextStyle(
                color: _green,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cat {
  final String icon;
  final String label;
  final String key;
  const _Cat(this.icon, this.label, this.key);
}
