import 'package:flutter_test/flutter_test.dart';
import 'package:arsky/main.dart';

void main() {
  testWidgets('App launches and renders VYOM header', (WidgetTester tester) async {
    await tester.pumpWidget(const VyomApp());
    expect(find.text('VYOM'), findsOneWidget);
  });
}
