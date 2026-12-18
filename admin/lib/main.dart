import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:matrial_shared/matrial_shared.dart';

import 'core/theme/admin_theme.dart';
import 'core/services/firebase_options_admin.dart';
import 'providers/admin_provider.dart';
import 'providers/armada_provider.dart';
import 'features/auth/admin_login_screen.dart';
import 'features/dashboard/admin_dashboard_screen.dart';
import 'features/katalog/katalog_screen.dart';
import 'features/pesanan/pesanan_screen.dart';
import 'features/laporan/laporan_screen.dart';
import 'features/akun/akun_toko_screen.dart';
import 'features/armada/armada_screen.dart';

bool _firebaseReady = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: AdminFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 20));
    _firebaseReady = true;
  } catch (_) {
    _firebaseReady = false;
  }
  if (_firebaseReady) {
    await SharedProductStore.instance.initialize();
    await SharedOrderStore.instance.initialize();
    await SharedArmadaStore.instance.initialize();
  }
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Kalau Firebase gagal load (misal di web tanpa internet),
    // langsung masuk ke home tanpa login agar app tetap bisa dipakai.
    final startRoute = _firebaseReady ? '/login' : '/home';

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => ArmadaProvider()),
      ],
      child: MaterialApp(
        title: 'Admin - Tunas Harapan',
        debugShowCheckedModeBanner: false,
        theme: AdminTheme.light,
        initialRoute: startRoute,
        routes: {
          '/login': (_) => const AdminLoginScreen(),
          '/home': (_) => const AdminShell(),
          '/armada': (_) => const ArmadaScreen(),
        },
      ),
    );
  }
}

// ── Shell: satu Scaffold + IndexedStack + BottomNavigationBar ───────────────
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  @override
  Widget build(BuildContext context) {
    final idx = context.watch<AdminProvider>().currentTabIndex;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: IndexedStack(
        index: idx,
        children: const [
          Material(child: AdminDashboardScreen()),
          Material(child: KatalogScreen()),
          Material(child: PesananScreen()),
          Material(child: LaporanScreen()),
          Material(child: ArmadaScreen()),
          Material(child: AkunTokoScreen()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: idx,
        onTap: (i) => context.read<AdminProvider>().setTabIndex(i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFE85D04),
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        backgroundColor: Colors.white,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Katalog',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_rounded),
            label: 'Armada',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            label: 'Akun Toko',
          ),
        ],
      ),
    );
  }
}
