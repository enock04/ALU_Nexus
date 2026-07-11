import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/role_shell.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../../auth/application/auth_providers.dart';
import '../../notifications/application/notification_providers.dart';
import '../application/discovery_providers.dart';
import 'widgets/category_filter_button.dart';

String _initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  final letters = parts.take(2).map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
  return letters.isEmpty ? '?' : letters;
}

String _timeAgo(DateTime at) {
  final diff = DateTime.now().difference(at);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

/// Student Home tab — a light, personalized landing screen (greeting, a
/// featured "Recommended" posting, quick category browsing). The full
/// searchable/paginated list lives on the separate Opportunities tab
/// (Section 8.1 of the technical report); tapping a category here jumps
/// there pre-filtered. Live: a startup publishing or closing a posting
/// updates the recommended card immediately (see
/// docs/Phase1_Architecture_and_Firestore_Schema.md §3.2).
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  void _openCategory(WidgetRef ref, OpportunityCategory category) {
    ref.read(pendingOpportunityCategoryProvider.notifier).state = category;
    ref.read(studentShellIndexProvider.notifier).state = 1;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroAsync = ref.watch(openOpportunitiesProvider((category: null, limit: 1)));
    final savedIds = ref.watch(savedOpportunityIdsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final name = ref.watch(currentUserProfileProvider).valueOrNull?.name ?? '';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $name 👋',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        Text(
                          'Find meaningful ways to contribute',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Badge(
                      isLabelVisible: unreadCount > 0,
                      label: Text('$unreadCount'),
                      child: const Icon(Icons.notifications_outlined, color: Colors.white),
                    ),
                    tooltip: 'Notifications',
                    onPressed: () => context.pushNamed('notifications'),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(
                      _initialsOf(name),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: heroAsync.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(message: error.toString()),
                data: (opportunities) {
                  if (opportunities.isEmpty) return const SizedBox.shrink();
                  final hero = opportunities.first;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recommended', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      _HeroCard(
                        opportunity: hero,
                        isSaved: savedIds.contains(hero.id),
                        onToggleSaved: () => ref
                            .read(savedOpportunitiesControllerProvider.notifier)
                            .toggleSaved(opportunityId: hero.id, saved: !savedIds.contains(hero.id)),
                        onTap: () => context.pushNamed('opportunity-detail', pathParameters: {'id': hero.id}),
                      ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Browse by category', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final category in OpportunityCategory.values)
                        CategoryFilterButton(
                          category: category,
                          selected: false,
                          onTap: () => _openCategory(ref, category),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.opportunity,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onTap,
  });

  final Opportunity opportunity;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                ),
                IconButton(
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: Colors.white),
                  onPressed: onToggleSaved,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              opportunity.title,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(opportunity.startupName, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                _HeroChip(label: opportunity.category.value),
                _HeroChip(label: opportunity.location.value),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${opportunity.durationLabel} · Posted ${_timeAgo(opportunity.createdAt)}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(9)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
    );
  }
}
