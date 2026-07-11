import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../opportunities/application/discovery_providers.dart';
import '../../opportunities/presentation/widgets/category_icon.dart';

/// Reuses [openOpportunitiesProvider] with a broad limit and filters to the
/// student's bookmarks client-side, the same pattern the Home tab's own
/// "Saved" filter already uses — rather than a second, dedicated query.
class SavedOpportunitiesScreen extends ConsumerWidget {
  const SavedOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunitiesAsync = ref.watch(openOpportunitiesProvider((category: null, limit: 200)));
    final savedIds = ref.watch(savedOpportunityIdsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved opportunities')),
      body: opportunitiesAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (opportunities) {
          final saved = opportunities.where((o) => savedIds.contains(o.id)).toList();
          if (saved.isEmpty) {
            return Center(
              child: Text('No saved opportunities yet.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: saved.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final opportunity = saved[index];
              return ListTile(
                leading: CategoryIcon(category: opportunity.category),
                title: Text(opportunity.title),
                subtitle: Text('${opportunity.startupName} · ${opportunity.category.value}'),
                trailing: IconButton(
                  icon: const Icon(Icons.bookmark),
                  tooltip: 'Remove bookmark',
                  onPressed: () => ref
                      .read(savedOpportunitiesControllerProvider.notifier)
                      .toggleSaved(opportunityId: opportunity.id, saved: false),
                ),
                onTap: () => context.pushNamed('opportunity-detail', pathParameters: {'id': opportunity.id}),
              );
            },
          );
        },
      ),
    );
  }
}
