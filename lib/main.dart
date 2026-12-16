import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/user_mock_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/user_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/user/presentation/user_list_screen.dart';

// Set at build/run time when your MSG91 backend proxy is ready:
// flutter run --dart-define=MSG91_BASE_URL=https://your-proxy.example.com
const String _msg91BaseUrl = String.fromEnvironment('MSG91_BASE_URL');

void main() {
  final AuthRepository authRepository = _msg91BaseUrl.isNotEmpty
      ? Msg91AuthRepository(baseUrl: _msg91BaseUrl)
      : MockAuthRepository();

  runApp(MyApp(authRepository: authRepository));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({super.key, required this.authRepository});

  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepositoryImpl(UserMockDataSource());

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepository)),
      ],
      child: MaterialApp(
        title: 'TotalX Flutter Test',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginScreen(),
        routes: {
          '/users': (_) => UserListScreen(repository: userRepository),
        },
      ),
    );
  }
}