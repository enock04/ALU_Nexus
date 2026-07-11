import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/auth/app_user.dart';
import '../../auth/application/auth_providers.dart';
import '../application/profile_providers.dart';

/// Shared profile tab for all three roles — the same screen adapts its
/// stats row and menu items to the signed-in user's role, rather than three
/// near-duplicate screens.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Profile'),
      body: userAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (user) {
          if (user == null) return const LoadingView();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _ProfileHeader(user: user),
              const SizedBox(height: 24),
              switch (user.role) {
                UserRole.student => const _StudentStats(),
                UserRole.startupFounder => const _FounderStats(),
                UserRole.admin => const SizedBox.shrink(),
              },
              const SizedBox(height: 12),
              _MenuTile(
                icon: Icons.person_outline,
                label: 'My Profile',
                onTap: () => context.pushNamed('edit-profile'),
              ),
              if (user.role == UserRole.student) ...[
                _MenuTile(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Skills & Interests',
                  onTap: () => context.pushNamed('skills-interests'),
                ),
                _MenuTile(
                  icon: Icons.bookmark_outline,
                  label: 'Saved Opportunities',
                  onTap: () => context.pushNamed('saved-opportunities'),
                ),
              ],
              _MenuTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                onTap: () => context.pushNamed('notifications'),
              ),
              _MenuTile(
                icon: Icons.chat_bubble_outline,
                label: 'Messages',
                onTap: () => context.pushNamed('messages'),
              ),
              _MenuTile(
                icon: Icons.help_outline,
                label: 'Help & Support',
                onTap: () => context.pushNamed('help-support'),
              ),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              _MenuTile(
                icon: Icons.logout,
                label: 'Logout',
                iconColor: context.colors.statusRejectedText,
                onTap: () => ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  String get _initials {
    final parts = user.name.trim().split(RegExp(r'\s+'));
    final letters = parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  String get _roleLabel => switch (user.role) {
        UserRole.student => 'Student',
        UserRole.startupFounder => 'Startup founder',
        UserRole.admin => 'Admin',
      };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            _initials,
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        Text(user.name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 2),
        Text('$_roleLabel · ${user.email}', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _StudentStats extends ConsumerWidget {
  const _StudentStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(studentApplicationStatsProvider);
    return _StatsRow(entries: [
      (stats.total, 'Applications'),
      (stats.shortlisted, 'Shortlisted'),
      (stats.accepted, 'Accepted'),
    ]);
  }
}

class _FounderStats extends ConsumerWidget {
  const _FounderStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(founderPostingStatsProvider);
    return _StatsRow(entries: [
      (stats.postings, 'Postings'),
      (stats.open, 'Open'),
      (stats.applicants, 'Applicants'),
    ]);
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.entries});

  final List<(int, String)> entries;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (value, label) in entries) ...[
          if (entries.first.$2 != label) const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: context.colors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text('$value', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.label, required this.onTap, this.iconColor});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconColor),
      title: Text(label, style: TextStyle(color: iconColor)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
