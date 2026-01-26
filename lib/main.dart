import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'package:omnimise/screens/main_wrapper_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'utils/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen to authentication state changes
    ref.listen(authProvider, (previous, next) {
      if (next == null && previous != null) {
        // User logged out - reset navigation stack to root
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthWrapper()),
          (route) => false,
        );
      }
    });

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Omnimise App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final init = ref.watch(appInitializedProvider);

    return init.when(
      data: (_) {
        final authState = ref.watch(authProvider);
        if (authState != null) {
          return const MainWrapperScreen();
        } else {
          return const AuthScreen();
        }
      },
      loading: () => const _AppInitialLoading(),
      error: (e, stack) =>
          const AuthScreen(), // Fallback to AuthScreen on error
    );
  }
}

class _AppInitialLoading extends StatelessWidget {
  const _AppInitialLoading();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Using a custom loader that matches the app's aesthetic
            SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(
                color: AppColors.neonYellow,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'OMNIMISE',
              style: TextStyle(
                color: AppColors.neonYellow,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 4.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
