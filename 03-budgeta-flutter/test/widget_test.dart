import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:budgeta/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows an empty-state call to action for new users', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BudgetaApp());
    await tester.pumpAndSettle();

    expect(find.text('Mulai catat keuangan kamu'), findsOneWidget);
  });
}
