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

  testWidgets('Farmer ledger saves a due entry', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());

    await tester.ensureVisible(find.text('Farmer Ledger'));
    await tester.tap(find.text('Farmer Ledger'));
    await tester.pumpAndSettle();
    expect(find.text('TOTAL OUTSTANDING'), findsOneWidget);

    await tester.tap(find.text('Add entry'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Farmer name'), 'Ramesh');
    await tester.enterText(find.widgetWithText(TextField, 'Amount (₹)'), '1200');
    await tester.tap(find.text('Save ledger entry'));
    await tester.pumpAndSettle();

    expect(find.text('Ramesh'), findsOneWidget);
    expect(find.text('₹1200.00'), findsNWidgets(2));
  });
  testWidgets('Crop manager opens from dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());
    await tester.ensureVisible(find.text('Crop Manager'));
    await tester.tap(find.text('Crop Manager'));
    await tester.pumpAndSettle();
    expect(find.text('No crops added yet'), findsOneWidget);
    expect(find.text('Add your first crop'), findsOneWidget);
  });

  testWidgets('Crop profit calculator calculates estimated profit', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());

    await tester.ensureVisible(find.text('Crop Profit'));
    await tester.tap(find.text('Crop Profit'));
    await tester.pumpAndSettle();

    expect(find.text('Crop details'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Cultivated area'), '2');
    await tester.enterText(find.widgetWithText(TextField, 'Expected yield per acre'), '1000');
    await tester.enterText(find.widgetWithText(TextField, 'Expected selling price'), '20');
    await tester.enterText(find.widgetWithText(TextField, 'Total farming expenses'), '15000');
    await tester.pump();

    expect(find.text('₹40000.00'), findsOneWidget);
    expect(find.text('₹25000.00'), findsOneWidget);
  });
  testWidgets('Farm Toolkit opens from dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());
    await tester.ensureVisible(find.text('Farm Toolkit'));
    await tester.tap(find.text('Farm Toolkit'));
    await tester.pumpAndSettle();
    expect(find.text('Seed requirement calculator'), findsOneWidget);
  });

  testWidgets('Crop Guidance opens and shows common crop issues', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());
    await tester.ensureVisible(find.text('Crop Guidance'));
    await tester.tap(find.text('Crop Guidance'));
    await tester.pumpAndSettle();
    expect(find.text('Leaf curl'), findsOneWidget);
    expect(find.text('Search crop or problem'), findsOneWidget);
  });


  testWidgets('Government schemes page opens from dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());
    await tester.ensureVisible(find.text('Government Schemes & Services'));
    await tester.tap(find.text('Government Schemes & Services'));
    await tester.pumpAndSettle();
    expect(find.text('PM-KISAN Samman Nidhi'), findsOneWidget);
    await tester.ensureVisible(find.text('Documents checklist'));
    expect(find.text('Documents checklist'), findsOneWidget);
  });

  testWidgets('Farmer land records can be added', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KrishiMitraApp());
    await tester.ensureVisible(find.text('Farmer Land Records'));
    await tester.tap(find.text('Farmer Land Records'));
    await tester.pumpAndSettle();
    expect(find.text('No land records yet'), findsOneWidget);
    await tester.tap(find.text('Add land record'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Survey number *'), '42/3');
    await tester.enterText(find.widgetWithText(TextFormField, 'Village'), 'Hoskote');
    await tester.enterText(find.widgetWithText(TextFormField, 'District'), 'Bengaluru Rural');
    await tester.enterText(find.widgetWithText(TextFormField, 'Area (acres)'), '1');
    await tester.enterText(find.widgetWithText(TextFormField, 'Area (guntas)'), '20');
    await tester.enterText(find.widgetWithText(TextFormField, 'Crop grown'), 'Ragi');
    await tester.tap(find.text('Save land record'));
    await tester.pumpAndSettle();
    expect(find.textContaining('42/3'), findsOneWidget);
    expect(find.textContaining('Hoskote'), findsOneWidget);
    expect(find.text('Ragi'), findsOneWidget);
  });

}
