import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/role_shell.dart';
import '../../../domain/startups/startup.dart';
import '../../auth/application/auth_providers.dart';
import '../../messaging/presentation/messages_inbox_screen.dart';
import '../../opportunities/presentation/my_opportunities_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../application/startup_providers.dart';
import 'create_startup_screen.dart';

/// Role landing screen for `startup_founder` users. Routes between
/// registration, pending/approved/rejected status, based on live Firestore
/// state — no local state of its own.
class StartupHomeScreen extends ConsumerWidget {
  const StartupHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider);

    return profile.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(body: ErrorView(message: error.toString())),
      data: (user) {
        if (user == null) return const Scaffold(body: LoadingView());
        if (user.startupId == null) return const CreateStartupScreen();
        return const _StartupStatusView();
      },
    );
  }
}

/// Watches the founder's startup and either shows its live status (wrapped
/// in the app's own Scaffold/AppBar) or, when rejected, hands off entirely
/// to [CreateStartupScreen] — which brings its own Scaffold, so it must be
/// returned as-is rather than nested inside another one.
class _StartupStatusView extends ConsumerWidget {
  const _StartupStatusView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startupAsync = ref.watch(currentFounderStartupProvider);

    return startupAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(body: ErrorView(message: error.toString())),
      data: (startup) {
        if (startup == null) return const Scaffold(body: LoadingView());

        // Both bring their own Scaffold, so they're returned as-is rather
        // than nested inside the generic "pending" Scaffold below.
        return switch (startup.verificationStatus) {
          VerificationStatus.rejected => CreateStartupScreen(existing: startup),
          VerificationStatus.approved => RoleShell(
              indexProvider: founderShellIndexProvider,
              tabs: const [MyOpportunitiesScreen(), MessagesInboxScreen(), ProfileScreen()],
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.work_outline),
                  selectedIcon: Icon(Icons.work),
                  label: 'Postings',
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
          VerificationStatus.pending => Scaffold(
              appBar: AppBar(
                title: const Text('ALU Nexus'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Sign out',
                    onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                  ),
                ],
              ),
              body: _StatusView(
                icon: Icons.hourglass_top_outlined,
                title: 'Verification pending',
                message: '"${startup.name}" has been submitted for review. '
                    "You'll be notified once an admin approves or rejects it.",
              ),
            ),
        };
      },
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
