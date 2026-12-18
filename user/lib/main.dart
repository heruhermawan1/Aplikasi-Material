import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/auth_service.dart';
import 'core/services/firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'package:matrial_shared/matrial_shared.dart';

import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/complete_profile_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/home/main_screen.dart';
import 'features/product/product_list_screen.dart';
import 'features/product/product_detail_screen.dart';
import 'features/product/search_screen.dart';
import 'features/category/category_screen.dart';
import 'features/cart/cart_screen.dart';
import 'features/checkout/checkout_screen.dart';
import 'features/checkout/payment_success_screen.dart';
import 'features/order/order_list_screen.dart';
import 'features/order/order_tracking_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/profile/membership_screen.dart';
import 'features/promo/promo_screen.dart';
import 'features/calculator/calculator_screen.dart';
import 'features/project/project_screen.dart';
import 'features/chat/chat_screen.dart';
import 'features/notification/notification_screen.dart';
import 'features/wishlist/wishlist_screen.dart';
import 'features/staff/staff_dashboard_screen.dart';
import 'features/staff/staff_inventory_screen.dart';
import 'features/staff/staff_analytics_screen.dart';
import 'features/profile/edit_profile_screen.dart';
import 'features/profile/settings_screen.dart';
import 'features/profile/address_screen.dart';
import 'features/request/request_material_screen.dart';
import 'features/wholesale/wholesale_screen.dart';
import 'features/reseller/reseller_screen.dart';
import 'features/payment/payment_methods_screen.dart';
import 'features/invoice/invoice_screen.dart';
import 'features/profile/pusat_bantuan_screen.dart';
import 'features/checkout/waiting_payment_screen.dart';
import 'features/admin/login_admin.dart';
import 'features/order/order_detail_screen.dart';
import 'features/order/tracking_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.initialize(options: DefaultFirebaseOptions.currentPlatform);
  if (AuthService.isFirebaseReady) {
    await SharedProductStore.instance.initialize();
    await SharedOrderStore.instance.initialize();
  }
  runApp(const MaterialKuApp());
}

class MaterialKuApp extends StatelessWidget {
  const MaterialKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final provider = AppProvider();
        provider.listenToSharedStore();
        return provider;
      },
      child: Consumer<AppProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'MaterialKu',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/splash',
            routes: {
              '/splash': (_) => const SplashScreen(),
              '/onboarding': (_) => const OnboardingScreen(),
              '/login': (_) => const LoginScreen(),
              '/register': (_) => const RegisterScreen(),
              '/complete-profile': (_) => const CompleteProfileScreen(),
              '/otp': (_) => const OtpScreen(),
              '/forgot-password': (_) => const ForgotPasswordScreen(),
              '/home': (_) => const MainScreen(),
              '/products': (_) => const ProductListScreen(),
              '/product-detail': (_) => const ProductDetailScreen(),
              '/search': (_) => const SearchScreen(),
              '/categories': (_) => const CategoryScreen(),
              '/cart': (_) => const CartScreen(),
              '/checkout': (_) => const CheckoutScreen(),
              '/payment-success': (_) => const PaymentSuccessScreen(),
              '/orders': (_) => const OrderListScreen(),
              '/order-detail': (_) => const OrderTrackingScreen(),
              '/order-tracking': (_) => const OrderTrackingScreen(),
              '/profile': (_) => const ProfileScreen(),
              '/membership': (_) => const MembershipScreen(),
              '/promo': (_) => const PromoScreen(),
              '/vouchers': (_) => const PromoScreen(),
              '/calculator': (_) => const CalculatorScreen(),
              '/projects': (_) => const ProjectScreen(),
              '/chat': (_) => const ChatScreen(),
              '/notifications': (_) => const NotificationScreen(),
              '/wishlist': (_) => const WishlistScreen(),
              '/request-material': (_) => const RequestMaterialScreen(),
              '/wholesale': (_) => const WholesaleScreen(),
              '/reseller': (_) => const ResellerScreen(),
              '/settings': (_) => const SettingsScreen(),
              '/edit-profile': (_) => const EditProfileScreen(),
              '/addresses': (_) => const AddressScreen(),
              '/payment-methods': (_) => const PaymentMethodsScreen(),
              '/staff-dashboard': (_) => const StaffDashboardScreen(),
              '/staff-orders': (_) => const OrderListScreen(),
              '/staff-products': (_) => const ProductListScreen(),
              '/staff-inventory': (_) => const StaffInventoryScreen(),
              '/staff-analytics': (_) => const StaffAnalyticsScreen(),
              '/invoice': (_) => const InvoiceScreen(),
              '/admin-login': (_) => const AdminLoginScreen(),
              '/pusat-bantuan': (_) => const PusatBantuanScreen(),
              '/waiting-payment': (_) => const WaitingPaymentScreen(),
              '/order-detail-transaksi': (_) => const OrderDetailScreen(),
              '/tracking': (_) => const TrackingScreen(),
            },
          );
        },
      ),
    );
  }
}
