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
import '../../features/auth/presentation/pages/interest_selection_screen.dart';
import '../../features/auth/presentation/pages/suggested_follows_screen.dart';
import '../../features/post/presentation/screens/media_selection_screen.dart';
import '../../features/post/presentation/screens/edit_media_screen.dart';
import '../../features/post/presentation/screens/filter_screen.dart';
import '../../features/post/presentation/screens/caption_screen.dart';
import '../../features/post/presentation/screens/publish_screen.dart';
import '../features/reels/presentation/pages/reels_feed_screen.dart';
import '../features/explore/presentation/pages/explore_screen.dart';
import '../features/search/presentation/pages/search_results_screen.dart';
import '../features/notifications/presentation/pages/notifications_screen.dart';
import '../../features/create/presentation/pages/create_reel_screen.dart';
import '../../features/create/presentation/pages/reel_video_edit_screen.dart';
import '../../features/create/presentation/pages/reel_audio_screen.dart';
import '../../features/create/presentation/pages/reel_caption_screen.dart';
import '../../features/create/presentation/bloc/create_reel_bloc.dart';
import '../../features/create/presentation/pages/create_story_screen.dart';
import '../../features/create/presentation/pages/story_edit_screen.dart';
import '../../features/create/presentation/bloc/create_story_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection_container.dart' as di;
import 'package:image_picker/image_picker.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _exploreTabNavigatorKey = GlobalKey<NavigatorState>();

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
      path: '/auth/verify-email',
      builder: (context, state) {
        final email = state.extra as String? ?? '';
        return EmailVerificationScreen(email: email);
      },
    ),
    GoRoute(
      path: '/setup-profile',
      builder: (context, state) => const Placeholder(color: Colors.purple), // Setup Profile placeholder
    ),
    GoRoute(
      path: '/onboarding/interests',
      builder: (context, state) => const InterestSelectionScreen(),
    ),
    GoRoute(
      path: '/onboarding/suggested',
      builder: (context, state) => const SuggestedFollowsScreen(),
    ),
    // Post Creation Flow
    GoRoute(
      path: '/post/media',
      builder: (context, state) => const MediaSelectionScreen(),
    ),
    GoRoute(
      path: '/post/edit',
      builder: (context, state) {
        final files = state.extra as List<XFile>;
        return EditMediaScreen(initialFiles: files);
      },
    ),
    GoRoute(
      path: '/post/filter',
      builder: (context, state) {
        final files = state.extra as List<XFile>;
        return FilterScreen(files: files);
      },
    ),
    GoRoute(
      path: '/post/caption',
      builder: (context, state) {
        final files = state.extra as List<XFile>;
        return CaptionScreen(files: files);
      },
    ),
    GoRoute(
      path: '/post/publish',
      builder: (context, state) {
        final postData = state.extra as Map<String, dynamic>;
        return PublishScreen(postData: postData);
      },
    ),
    // Create Reel Flow
    ShellRoute(
      builder: (context, state, child) {
        return BlocProvider.value(
          value: di.sl<CreateReelBloc>(),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/create/reel',
          builder: (context, state) => const CreateReelScreen(),
        ),
        GoRoute(
          path: '/create/reel/edit',
          builder: (context, state) => const ReelVideoEditScreen(),
        ),
        GoRoute(
          path: '/create/reel/audio',
          builder: (context, state) => const ReelAudioScreen(),
        ),
        GoRoute(
          path: '/create/reel/caption',
          builder: (context, state) => const ReelCaptionScreen(),
        ),
      ],
    ),
    // Create Story Flow
    ShellRoute(
      builder: (context, state, child) {
        return BlocProvider.value(
          value: di.sl<CreateStoryBloc>(),
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/create/story',
          builder: (context, state) => const CreateStoryScreen(),
        ),
        GoRoute(
          path: '/create/story/edit',
          builder: (context, state) => const StoryEditScreen(),
        ),
      ],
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
          navigatorKey: _exploreTabNavigatorKey,
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) => const ExploreScreen(),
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
              builder: (context, state) => const ReelsFeedScreen(),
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
    // Search Route
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/search',
      builder: (context, state) => const SearchResultsScreen(),
    ),
    // Notifications Route
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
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
