import 'package:flutter_test/flutter_test.dart';
import 'package:krishi_mitra/main.dart';

void main() {
  testWidgets('Krishi Mitra home screen loads', (tester) async {
    await tester.pumpWidget(const KrishiMitraApp());

    expect(find.text('KRISHI MITRA'), findsOneWidget);
    expect(find.text('Farming Tools'), findsOneWidget);
    expect(find.text('Tractor Calculator'), findsOneWidget);
  });
}
