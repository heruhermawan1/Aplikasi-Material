import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/product_card.dart';
import '../../models/product_model.dart';
import '../../providers/app_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';
  final List<String> _recentSearches = [
    'semen tiga roda',
    'besi beton 10mm',
    'keramik roman 60x60',
  ];
  final List<String> _popularSearches = [
    'Semen',
    'Pasir',
    'Besi',
    'Keramik',
    'Bata',
    'Cat Dulux',
    'Pipa PVC',
  ];

  List<ProductModel> get _results {
    if (_query.isEmpty) return [];
    return context.read<AppProvider>().allProducts
        .where(
          (p) =>
              p.name.toLowerCase().contains(_query.toLowerCase()) ||
              p.category.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (val) => setState(() => _query = val),
          decoration: InputDecoration(
            hintText: 'Cari semen, pasir, besi, keramik...',
            border: InputBorder.none,
            filled: false,
            hintStyle: AppTextStyles.bodySmall,
            suffixIcon: _query.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _ctrl.clear();
                      setState(() => _query = '');
                    },
                    child: const Icon(Icons.close_rounded, size: 18),
                  )
                : null,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: _query.isEmpty ? _buildSuggestions() : _buildResults(provider),
    );
  }

  Widget _buildSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pencarian Terbaru', style: AppTextStyles.h4),
                TextButton(
                  onPressed: () => setState(() => _recentSearches.clear()),
                  child: Text(
                    'Hapus',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches.map((s) {
                return GestureDetector(
                  onTap: () {
                    _ctrl.text = s;
                    setState(() => _query = s);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 14,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 6),
                        Text(s, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Popular
          Text('Populer Dicari', style: AppTextStyles.h4),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _popularSearches.map((s) {
              return GestureDetector(
                onTap: () {
                  _ctrl.text = s;
                  setState(() => _query = s);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    s,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(AppProvider provider) {
    final results = _results;
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔍', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text('Produk tidak ditemukan', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text(
              'Coba kata kunci yang berbeda',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text(
                '${results.length} produk ditemukan',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.65,
            ),
            itemCount: results.length,
            itemBuilder: (_, index) {
              final product = results[index];
              return ProductCard(
                product: product,
                isWishlisted: provider.isWishlisted(product.id),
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
        ),
      ],
    );
  }
}
