import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import 'home_screen.dart';
import '../category/category_screen.dart';
import '../cart/cart_screen.dart';
import '../order/order_list_screen.dart';
import '../profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const _green = Color(0xFF2ECC71);
  static const _greenDark = Color(0xFF1A7A3C);
  static const _greenLight = Color(0xFFE8F5EE);
  static const _textActive = Color(0xFF1A7A3C);
  static const _textInactive = Color(0xFF374151);

  final List<Widget> _screens = const [
    HomeScreen(),
    CategoryScreen(),
    CartScreen(),
    OrderListScreen(),
    ProfileScreen(),
  ];

  static const _labels = [
    'Beranda',
    'Kategori',
    'Keranjang',
    'Pesanan',
    'Profil',
  ];

  // Icon untuk masing-masing tab
  static const _icons = [
    Icons.home_rounded,
    Icons.grid_view_rounded,
    Icons.shopping_bag_outlined,
    Icons.receipt_long_outlined,
    Icons.person_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final cartCount = provider.cartCount;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (i) {
                final isActive = _currentIndex == i;
                final isCart = i == 2;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _currentIndex = i),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon container
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: isActive
                                    ? const LinearGradient(
                                        colors: [
                                          Color(0xFF2ECC71),
                                          Color(0xFF1A7A3C),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      )
                                    : null,
                                color: isActive ? null : _greenLight,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _icons[i],
                                size: 26,
                                color: isActive ? Colors.white : _greenDark,
                              ),
                            ),
                            // Badge keranjang
                            if (isCart && cartCount > 0)
                              Positioned(
                                top: -4,
                                right: -4,
                                child: Container(
                                  width: 20,
                                  height: 20,
                                  decoration: const BoxDecoration(
                                    color: _green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      cartCount > 9 ? '9+' : '$cartCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        // Label
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isActive ? _textActive : _textInactive,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Garis bawah aktif
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: isActive ? 24 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: _greenDark,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
