import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/auth/app_user.dart';
import '../../features/admin/presentation/verification_detail_screen.dart';
import '../../features/admin/presentation/verification_queue_screen.dart';
import '../../features/applications/presentation/applicants_screen.dart';
import '../../features/applications/presentation/my_applications_screen.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_up_screen.dart';
import '../../features/messaging/presentation/chat_screen.dart';
import '../../features/messaging/presentation/messages_inbox_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/opportunities/presentation/discovery_screen.dart';
import '../../features/opportunities/presentation/opportunities_browse_screen.dart';
import '../../features/opportunities/presentation/opportunity_detail_screen.dart';
import '../../features/opportunities/presentation/opportunity_form_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/help_support_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/saved_opportunities_screen.dart';
import '../../features/profile/presentation/skills_interests_screen.dart';
import '../../features/startups/presentation/startup_home_screen.dart';
import '../widgets/role_shell.dart';

String _roleHome(UserRole role) => switch (role) {
      UserRole.student => '/home',
      UserRole.startupFounder => '/startup',
      UserRole.admin => '/admin',
    };

/// Single source of truth for navigation.
///
/// Rebuilds whenever auth state or the user's *role* changes, so
/// sign-in/sign-out/role changes re-evaluate `redirect` immediately without
/// a separate ChangeNotifier bridge — consistent with this app's
/// Riverpod-first design (see docs/Phase1_Architecture_and_Firestore_Schema.md
/// §3.1). Deliberately watches [currentUserRoleProvider] rather than the
/// full profile stream: watching the whole `AppUser` would recreate this
/// GoRouter (and every screen's local state with it) on any profile-doc
/// write, including ones unrelated to routing like bookmarking.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);
  final roleState = ref.watch(currentUserRoleProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // Auth state hasn't resolved its first event yet — stay on splash.
      if (authState.isLoading) return null;

      final isSignedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/sign-in' || state.matchedLocation == '/sign-up';

      if (!isSignedIn) return isAuthRoute ? null : '/sign-in';

      // Signed in — wait for the profile doc (carries `role`) before routing.
      if (roleState.isLoading) return null;
      final role = roleState.valueOrNull;
      if (role == null) return null;

      final roleHome = _roleHome(role);
      final isSplash = state.matchedLocation == '/';
      final isOwnArea = state.matchedLocation.startsWith(roleHome);
      // Notifications and messaging are role-agnostic (a founder and a
      // student both have both), so they're top-level routes rather than
      // nested under one role's home — see their GoRoute entries below.
      final isSharedArea = state.matchedLocation.startsWith('/notifications') ||
          state.matchedLocation.startsWith('/messages') ||
          state.matchedLocation.startsWith('/profile');

      if (isAuthRoute || isSplash || (!isOwnArea && !isSharedArea)) return roleHome;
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
        builder: (context, state) => RoleShell(
          indexProvider: studentShellIndexProvider,
          tabs: const [
            DiscoveryScreen(),
            OpportunitiesBrowseScreen(),
            MyApplicationsScreen(),
            MessagesInboxScreen(),
            ProfileScreen(),
          ],
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Opportunities',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Applications',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Messages',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
        routes: [
          GoRoute(
            path: 'opportunities/:id',
            name: 'opportunity-detail',
            builder: (context, state) => OpportunityDetailScreen(opportunityId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/startup',
        name: 'startup',
        builder: (context, state) => const StartupHomeScreen(),
        routes: [
          GoRoute(
            path: 'opportunities/new',
            name: 'opportunity-new',
            builder: (context, state) => const OpportunityFormScreen(),
          ),
          GoRoute(
            path: 'opportunities/:id/edit',
            name: 'opportunity-edit',
            builder: (context, state) => OpportunityFormScreen(opportunityId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'opportunities/:id/applicants',
            name: 'opportunity-applicants',
            builder: (context, state) => ApplicantsScreen(opportunityId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => RoleShell(
          indexProvider: adminShellIndexProvider,
          tabs: const [VerificationQueueScreen(), ProfileScreen()],
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Queue',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
        routes: [
          GoRoute(
            path: 'verification/:id',
            name: 'admin-verification-detail',
            builder: (context, state) => VerificationDetailScreen(startupId: state.pathParameters['id']!),
          ),
        ],
      ),
      // Shared across roles — see `isSharedArea` in `redirect` above.
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/messages',
        name: 'messages',
        builder: (context, state) => const MessagesInboxScreen(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'conversation',
            builder: (context, state) => ChatScreen(conversationId: state.pathParameters['id']!),
          ),
        ],
      ),
      // The Profile tab lives inside each role's shell above; these are just
      // its pushed drill-in screens, reachable from any role.
      GoRoute(
        path: '/profile/edit',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/skills-interests',
        name: 'skills-interests',
        builder: (context, state) => const SkillsInterestsScreen(),
      ),
      GoRoute(
        path: '/profile/saved-opportunities',
        name: 'saved-opportunities',
        builder: (context, state) => const SavedOpportunitiesScreen(),
      ),
      GoRoute(
        path: '/profile/help',
        name: 'help-support',
        builder: (context, state) => const HelpSupportScreen(),
      ),
    ],
  );
});
