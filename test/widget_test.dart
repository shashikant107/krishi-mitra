import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:krishi_mitra/main.dart';

void main() {
  testWidgets('Krishi Mitra home screen loads', (tester) async {
    await tester.pumpWidget(const KrishiMitraApp());

    expect(find.text('KRISHI MITRA'), findsOneWidget);
    expect(find.text('Farming Tools'), findsOneWidget);
    expect(find.text('Tractor Calculator'), findsOneWidget);
  });

  testWidgets('Tractor calculator calculates and displays total', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());

    await tester.tap(find.text('Tractor Calculator'));
    await tester.pumpAndSettle();

    expect(find.text('New tractor work'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Farmer name'), 'Ravi');
    await tester.enterText(find.widgetWithText(TextFormField, 'Working hours'), '2');
    await tester.enterText(find.widgetWithText(TextFormField, 'Rate per hour (₹)'), '500');
    await tester.pump();

    expect(find.text('₹1000.00'), findsOneWidget);
  });
}
