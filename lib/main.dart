import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/user_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/user/presentation/user_list_screen.dart';
import 'firebase_options.dart';

// Optional for Android APK: pass Web Client ID via --dart-define
const String _googleServerClientId =
    String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final AuthRepository authRepository = FirebaseGoogleAuthRepository(
    serverClientId:
        _googleServerClientId.isNotEmpty ? _googleServerClientId : null,
  );

  runApp(
    MyApp(
      authRepository: authRepository,
      userRepository: FirestoreUserRepository(),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;
  final UserRepository userRepository;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.userRepository,
  });

  @override
  Widget build(BuildContext context) {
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