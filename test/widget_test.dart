import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expense_wise/main.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive in test environment
  await Hive.initFlutter();

  // Mock boxes for test
  var txBox = await Hive.openBox('test_transactionsBox');
  var prefsBox = await Hive.openBox('test_preferencesBox'); // ✅ Add this

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Pump the app with required Hive boxes
    await tester.pumpWidget(
      MyApp(
        transactionsBox: txBox,
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
