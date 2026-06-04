import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/auth/presentation/pages/login_screen.dart';
import '../../features/auth/presentation/pages/register_screen.dart';
import '../../features/auth/presentation/pages/email_verification_screen.dart';
import 'presentation/main_shell_screen.dart';
import '../../features/feed/presentation/screens/home_feed_screen.dart';
import '../../features/profile/presentation/screens/own_profile_screen.dart';
import '../../features/profile/presentation/screens/user_profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const Placeholder(color: Colors.orange), // Onboarding placeholder
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) => const EmailVerificationScreen(),
    ),
    GoRoute(
      path: '/setup-profile',
      builder: (context, state) => const Placeholder(color: Colors.purple), // Setup Profile placeholder
    ),
    GoRoute(
      path: '/interests',
      builder: (context, state) => const Placeholder(color: Colors.yellow), // Interests placeholder
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShellScreen(navigationShell: navigationShell);
      },
      branches: [
        // Tab 1: Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeFeedScreen(),
            ),
          ],
        ),
        // Tab 2: Explore
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) => const Placeholder(color: Colors.greenAccent),
            ),
          ],
        ),
        // Tab 3: Create (Dummy branch, intercepted by UI)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/create-tab',
              builder: (context, state) => const Placeholder(),
            ),
          ],
        ),
        // Tab 4: Reels
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reels',
              builder: (context, state) => const Placeholder(color: Colors.orangeAccent),
            ),
          ],
        ),
        // Tab 5: Profile
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const OwnProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  parentNavigatorKey: _rootNavigatorKey, // Overlay shell
                  builder: (context, state) => const EditProfileScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    // Other Users Profile
    GoRoute(
      path: '/user/:username',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => UserProfileScreen(
        username: state.pathParameters['username']!,
      ),
    ),
    // Create Modal routes
    GoRoute(
      path: '/create/post',
      builder: (context, state) => const Placeholder(color: Colors.red),
    ),
    GoRoute(
      path: '/create/reel',
      builder: (context, state) => const Placeholder(color: Colors.redAccent),
    ),
    GoRoute(
      path: '/create/story',
      builder: (context, state) => const Placeholder(color: Colors.redAccent),
    ),
  ],
);
