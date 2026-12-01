
import 'package:go_router/go_router.dart';

import 'auth_service.dart';
import 'home_page.dart';
import 'fav_page.dart';
import 'login_page.dart';
import 'signup_page.dart';

final router = GoRouter(
  initialLocation: '/home',

  redirect: (context, state) async {
    final currentUser = await AuthService.getCurrentUser();

    final isLoggedIn = currentUser != null;
    final isLoggingIn = state.matchedLocation == '/login';
    final isSigningUp = state.matchedLocation == '/signup';

    // User is not logged in.
    if (!isLoggedIn && !isLoggingIn && !isSigningUp) {
      return '/login';
    }

    // User is already logged in.
    if (isLoggedIn && (isLoggingIn || isSigningUp)) {
      return '/home';
    }

    return null;
  },

  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),

    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupPage(),
    ),

    GoRoute(
      path: '/home',
      builder: (context, state) => const HomePage(),
    ),

    GoRoute(
      path: '/fav',
      builder: (context, state) => const FavPage(),
    ),
  ],
);
