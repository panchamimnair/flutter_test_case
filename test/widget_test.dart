import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_case/main.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}