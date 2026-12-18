import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/mk_button.dart';
import '../../providers/app_provider.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final wishlist = provider.wishlist;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Favorit (${wishlist.length})'),
      ),
      body: wishlist.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('❤️', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 16),
                  Text('Belum ada produk favorit', style: AppTextStyles.h3),
                  const SizedBox(height: 8),
                  Text(
                    'Simpan produk yang kamu suka di sini',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 200,
                    child: MKButton(
                      label: 'Jelajahi Produk',
                      onPressed: () =>
                          Navigator.pushNamed(context, '/products'),
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.65,
              ),
              itemCount: wishlist.length,
              itemBuilder: (_, index) {
                final product = wishlist[index];
                return ProductCard(
                  product: product,
                  isWishlisted: true,
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/product-detail',
                    arguments: product,
                  ),
                  onAddToCart: () => provider.addToCart(product),
                  onToggleWishlist: () => provider.toggleWishlist(product),
                );
              },
            ),
    );
  }
}

