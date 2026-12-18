import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/product_card.dart';
import '../../providers/app_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _green = Color(0xFF1A7A3C);
  static const _greenLight = Color(0xFFE8F5EE);
  static const _bg = Color(0xFFF5F6FA);

  // Kategori material dengan icon lokal
  static const _kategori = [
    _KatItem('assets/images/icon_Semen.png', 'Semen', 'Semen'),
    _KatItem('assets/images/Icon_Besi.png', 'Besi', 'Besi Beton'),
    _KatItem('assets/images/Icon_Bata.png', 'Bata', 'Bata Merah'),
    _KatItem('assets/images/Icon_Cat.png', 'Cat', 'Cat'),
    _KatItem('assets/images/Icon_Keramik.png', 'Keramik', 'Keramik'),
    _KatItem('assets/images/Icon_Pipa.png', 'Pipa', 'Pipa PVC'),
    _KatItem('assets/images/Icon_Kayu.png', 'Kayu', 'Kayu'),
    _KatItem('assets/images/Icon_Atap.png', 'Atap', 'Atap'),
  ];

  // Layanan
  static const _layanan = [
    _LayananItem('assets/images/Icon_Pengiriman.png', 'Pengiriman', '/orders'),
    _LayananItem(
      'assets/images/icon_ambil_di_toko.png',
      'Ambil di Toko',
      '/orders',
    ),
    _LayananItem(
      'assets/images/Icon_Pembayaran.png',
      'Pembayaran',
      '/payment-methods',
    ),
    _LayananItem('assets/images/Icon_Promo.png', 'Promo', '/promo'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final allProducts = provider.allProducts;
    final bestsellers =
        allProducts.where((p) => p.isBestseller).take(6).toList();
    final promos = allProducts.where((p) => p.isPromo).take(6).toList();
    final rekomendasi = allProducts.take(4).toList();

    return Scaffold(
      backgroundColor: provider.isDarkMode ? AppColors.darkBackground : _bg,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 56,
            flexibleSpace: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Logo
                    const Text(
                      'MATERIALKU',
                      style: TextStyle(
                        color: _green,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const Spacer(),
                    // Notif
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/notifications'),
                      child: badges.Badge(
                        showBadge: provider.unreadNotifications > 0,
                        badgeContent: Text(
                          '${provider.unreadNotifications}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                        badgeStyle: const badges.BadgeStyle(
                          badgeColor: AppColors.secondary,
                          padding: EdgeInsets.all(3),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          size: 24,
                          color: Color(0xFF374151),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Avatar
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/profile'),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _green,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            provider.userName.isNotEmpty
                                ? provider.userName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Lokasi + Search ────────────────────────────
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    children: [
                      // Lokasi
                      GestureDetector(
                        onTap: () {},
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 15,
                              color: _green,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Lokasi Pengiriman',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Kalimalang, Jakarta Timur',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF111827),
                              ),
                            ),
                            const Icon(
                              Icons.expand_more_rounded,
                              size: 16,
                              color: Color(0xFF6B7280),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {},
                              child: const Text(
                                'Ubah',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Search bar
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/search'),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: const [
                              Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: Color(0xFF9CA3AF),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Cari material yang kamu butuhkan...',
                                style: TextStyle(
                                  color: Color(0xFF9CA3AF),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ── Promotional Banner ─────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/promo'),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/images/Promotional_Banner.png',
                        width: double.infinity,
                        fit: BoxFit.fitWidth,
                        filterQuality: FilterQuality.high,
                        errorBuilder: (_, __, ___) => _fallbackBanner(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Kategori Material ──────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kategori Material',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/categories'),
                        child: const Text(
                          'Semua',
                          style: TextStyle(
                            fontSize: 13,
                            color: _green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Row 1: 5 kategori
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ..._kategori
                          .take(5)
                          .map((k) => _buildKatItem(k, context)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Row 2: 3 kategori + Lihat Semua
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ..._kategori
                          .skip(5)
                          .take(3)
                          .map((k) => _buildKatItem(k, context)),
                      // Lihat Semua
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/categories'),
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _greenLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 22,
                                color: _green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Lihat\nSemua',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Layanan ───────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _layanan
                        .map((l) => _buildLayananItem(l, context))
                        .toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Terlaris Minggu Ini ────────────────────────
                _sectionHeader('Terlaris Minggu Ini', '/products'),
                const SizedBox(height: 10),
                SizedBox(
                  height: 130,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: bestsellers.take(5).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final p = bestsellers[i];
                      return _buildHorizontalProductCard(p, provider, context);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // ── Diskon Spesial ─────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Diskon Spesial',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                      Row(
                        children: const [
                          Icon(
                            Icons.bolt_rounded,
                            size: 14,
                            color: AppColors.secondary,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'Berakhir Segera',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ...promos
                    .take(2)
                    .map(
                      (p) => Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: _buildPromoCard(p, provider, context),
                      ),
                    ),

                const SizedBox(height: 20),

                // ── Rekomendasi ────────────────────────────────
                _sectionHeader('Rekomendasi Untukmu', '/products'),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.75,
                        ),
                    itemCount: rekomendasi.length,
                    itemBuilder: (_, i) {
                      final p = rekomendasi[i];
                      return ProductCard(
                        product: p,
                        isWishlisted: provider.isWishlisted(p.id),
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/product-detail',
                          arguments: p,
                        ),
                        onAddToCart: () => provider.addToCart(p),
                        onToggleWishlist: () => provider.toggleWishlist(p),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // ── Info Toko ──────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _greenLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.store_outlined,
                                size: 22,
                                color: _green,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Toko Bangunan Tunas Harapan',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  Text(
                                    'Pusat Material Bangunan Terlengkap & Terpercaya',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _infoRow(
                          Icons.location_on_outlined,
                          'Jl. Kemang Raya No. 6 Curug, Kalimalang',
                        ),
                        const SizedBox(height: 6),
                        _infoRow(
                          Icons.access_time_rounded,
                          'Buka Setiap Hari: 07:00 - 17:00 WIB',
                        ),
                        const SizedBox(height: 6),
                        _infoRow(
                          Icons.phone_outlined,
                          'WhatsApp CS: 0812-1010-1040',
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.map_outlined,
                              size: 16,
                              color: _green,
                            ),
                            label: const Text(
                              'Lihat Lokasi Toko',
                              style: TextStyle(
                                color: _green,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: _green),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildKatItem(_KatItem k, BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/products', arguments: k.key),
      child: SizedBox(
        width: 58,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.asset(
                  k.icon,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.category_outlined,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              k.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayananItem(_LayananItem l, BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, l.route),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  l.icon,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.delivery_dining_outlined,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF374151),
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalProductCard(
    product,
    AppProvider provider,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product-detail', arguments: product),
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Gambar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 80,
                height: 80,
                child: product.photoBytes.isNotEmpty
                    ? Image.memory(
                        product.photoBytes.first,
                        fit: BoxFit.cover,
                      )
                    : product.imageUrl.startsWith('assets/')
                    ? Image.asset(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF5F6FA),
                          child: const Icon(
                            Icons.inventory_2_outlined,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      )
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF5F6FA),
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Ready Stock',
                      style: TextStyle(
                        fontSize: 9,
                        color: Color(0xFF16A34A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.format(
                      product.hasDiscount
                          ? product.discountPrice!
                          : product.price,
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _green,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 11,
                        color: Color(0xFFFBBF24),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${product.rating}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      Text(
                        ' · ${product.reviewCount} terjual',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Tombol +
            GestureDetector(
              onTap: () => provider.addToCart(product),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard(product, AppProvider provider, BuildContext context) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/product-detail', arguments: product),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Gambar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 80,
                height: 80,
                child: product.photoBytes.isNotEmpty
                    ? Image.memory(
                        product.photoBytes.first,
                        fit: BoxFit.cover,
                      )
                    : product.imageUrl.startsWith('assets/')
                    ? Image.asset(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: const Color(0xFFF5F6FA)),
                      )
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: const Color(0xFFF5F6FA)),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.hasDiscount)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'HEMAT ${CurrencyFormatter.format(product.price - product.discountPrice!)}',
                        style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFFD97706),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.format(
                          product.hasDiscount
                              ? product.discountPrice!
                              : product.price,
                        ),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _green,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          CurrencyFormatter.format(product.price),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tersedia ${product.stock}+ Warna',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => provider.addToCart(product),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String route) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, route),
            child: const Text(
              'Lainnya',
              style: TextStyle(
                fontSize: 13,
                color: _green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallbackBanner() {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A7A3C), Color(0xFF22C55E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Text(
            'FLASH SALE',
            style: TextStyle(
              color: Color(0xFFFBBF24),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Promo Material\nMinggu Ini',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Diskon hingga 30% untuk semua kebutuhan bangunan besar',
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// ── Data classes ───────────────────────────────────────────────────────────────

class _KatItem {
  final String icon;
  final String label;
  final String key;
  const _KatItem(this.icon, this.label, this.key);
}

class _LayananItem {
  final String icon;
  final String label;
  final String route;
  const _LayananItem(this.icon, this.label, this.route);
}
