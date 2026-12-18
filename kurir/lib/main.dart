import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:matrial_shared/matrial_shared.dart';
import 'package:provider/provider.dart';

import 'core/services/firebase_options_kurir.dart';
import 'core/theme/kurir_theme.dart';
import 'providers/kurir_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: KurirFirebaseOptions.currentPlatform,
    ).timeout(const Duration(seconds: 20));
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }
  if (firebaseReady) {
    await SharedOrderStore.instance.initialize();
    await SharedArmadaStore.instance.initialize();
  }
  runApp(const KurirApp());
}

class KurirApp extends StatelessWidget {
  const KurirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => KurirProvider(),
      child: MaterialApp(
        title: 'MyDriver Express - Kurir Material',
        debugShowCheckedModeBanner: false,
        theme: KurirTheme.light,
        home: const _KurirAuthGate(),
      ),
    );
  }
}

class _KurirAuthGate extends StatelessWidget {
  const _KurirAuthGate();

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<KurirProvider>().isLoggedIn;
    return isLoggedIn ? const MainShell() : const LoginScreen();
  }
}
