import 'package:flutter_test/flutter_test.dart';
import 'package:matrial/main.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialKuApp());
    expect(find.byType(MaterialKuApp), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
