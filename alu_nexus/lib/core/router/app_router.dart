import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/onboarding/presentation/home_placeholder_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';

/// Single source of truth for navigation.
///
/// Rebuilds whenever [authStateChangesProvider] emits, so sign-in/sign-out
/// re-evaluates `redirect` immediately without a separate ChangeNotifier
/// bridge — consistent with this app's Riverpod-first design (see
/// docs/Phase1_Architecture_and_Firestore_Schema.md §3.1).
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Auth state hasn't resolved its first event yet — stay on splash.
      if (authState.isLoading) return null;

      final isSignedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/sign-in' || state.matchedLocation == '/sign-up';
      final isSplash = state.matchedLocation == '/';

      if (!isSignedIn && !isAuthRoute) return '/sign-in';
      if (isSignedIn && (isAuthRoute || isSplash)) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/sign-up',
        name: 'sign-up',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePlaceholderScreen(),
      ),
    ],
  );
});
