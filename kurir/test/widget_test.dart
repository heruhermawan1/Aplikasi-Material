import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kurir/core/theme/kurir_theme.dart';
import 'package:kurir/main.dart';
import 'package:kurir/providers/kurir_provider.dart';
import 'package:kurir/screens/bukti_pod_screen.dart';
import 'package:kurir/screens/detail_surat_jalan_screen.dart';
import 'package:kurir/screens/lapor_masalah_screen.dart';
import 'package:kurir/screens/pengaturan_akun_screen.dart';
import 'package:kurir/screens/sop_keselamatan_screen.dart';
import 'package:kurir/screens/suara_peta_screen.dart';
import 'package:kurir/screens/verifikasi_muat_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('MyDriver Kurir login and main navigation smoke test', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const KurirApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke MyDriver'), findsOneWidget);
    expect(find.text('PORTAL KURIR MATERIAL'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('MyDriver Express'), findsOneWidget);
    expect(find.text('Rp 420.000'), findsOneWidget);

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Daftar Tugas'), findsOneWidget);

    await tester.tap(find.text('Pengiriman'));
    await tester.pumpAndSettle();
    expect(find.text('Navigasi Pengantaran'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Surat Jalan'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Pengemudi'), findsOneWidget);
    expect(find.text('Udin'), findsOneWidget);
  });

  test('All 7 courier accounts authenticate with their respective avatars', () {
    final provider = KurirProvider();
    const expectedNames = [
      'Udin',
      'Parmin',
      'Edi',
      'Dina',
      'Majir',
      'Rinto',
      'Ropi',
    ];

    for (final name in expectedNames) {
      final err = provider.login(name.toLowerCase(), 'TunasHarapan42');
      expect(err, isNull);
      expect(provider.isLoggedIn, isTrue);
      expect(provider.driver.name, name);
      expect(provider.driver.avatarPath, 'assets/images/$name.jpg');
      provider.logout();
    }

    expect(provider.login('Udin', 'wrong_pass'), isNotNull);
    expect(provider.login('unknown_user', 'TunasHarapan42'), isNotNull);
  });

  testWidgets('All secondary operational screens render cleanly', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final provider = KurirProvider();
    final task = provider.primaryAssignment;

    Future<void> pumpScreen(Widget screen) async {
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: MaterialApp(
            theme: KurirTheme.light,
            home: screen,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await pumpScreen(DetailSuratJalanScreen(task: task));
    expect(find.text('Detail Surat Jalan'), findsOneWidget);

    await pumpScreen(VerifikasiMuatScreen(task: task));
    expect(find.text('Verifikasi & Muat Barang'), findsOneWidget);

    await pumpScreen(BuktiPodScreen(task: task));
    expect(find.textContaining('Bukti Pengantaran'), findsOneWidget);

    await pumpScreen(const PengaturanAkunScreen());
    expect(find.text('Pengaturan Akun & Keamanan'), findsOneWidget);

    await pumpScreen(const SuaraPetaScreen());
    expect(find.text('Suara & Preferensi Peta'), findsOneWidget);

    await pumpScreen(const SopKeselamatanScreen());
    expect(find.text('SOP & Keselamatan Kerja'), findsOneWidget);

    await pumpScreen(const LaporMasalahScreen());
    expect(find.text('Lapor Masalah Teknis'), findsOneWidget);
  });
}
