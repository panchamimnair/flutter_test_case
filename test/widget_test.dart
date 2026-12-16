import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_case/data/datasources/user_mock_datasource.dart';
import 'package:flutter_test_case/data/repositories/auth_repository.dart';
import 'package:flutter_test_case/data/repositories/user_repository.dart';
import 'package:flutter_test_case/main.dart';

void main() {
  testWidgets('Login screen renders Google Sign-In button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        authRepository: MockAuthRepository(),
        userRepository: UserRepositoryImpl(UserMockDataSource()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}