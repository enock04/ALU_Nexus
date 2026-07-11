import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../application/discovery_providers.dart';
import 'widgets/category_filter_button.dart';
import 'widgets/category_icon.dart';

const _pageSize = 10;

/// The full searchable, filterable, paginated opportunity list — split out
/// of the old combined Home screen so Home can stay a light dashboard while
/// this tab is the actual "browse everything" screen (Section 8.1 of the
/// technical report). Reads [pendingOpportunityCategoryProvider] once on
/// entry to pick up a category tapped on Home, then clears it.
class OpportunitiesBrowseScreen extends ConsumerStatefulWidget {
  const OpportunitiesBrowseScreen({super.key});

  @override
  ConsumerState<OpportunitiesBrowseScreen> createState() => _OpportunitiesBrowseScreenState();
}

class _OpportunitiesBrowseScreenState extends ConsumerState<OpportunitiesBrowseScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  OpportunityCategory? _category;
  int _limit = _pageSize;

  @override
  void initState() {
    super.initState();
    final pending = ref.read(pendingOpportunityCategoryProvider);
    if (pending != null) {
      _category = pending;
      Future.microtask(() => ref.read(pendingOpportunityCategoryProvider.notifier).state = null);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opportunitiesAsync = ref.watch(openOpportunitiesProvider((category: _category, limit: _limit)));
    final savedIds = ref.watch(savedOpportunityIdsProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Opportunities'),
      body: opportunitiesAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (opportunities) {
          final filtered = opportunities.where((o) {
            if (_query.isEmpty) return true;
            return o.title.toLowerCase().contains(_query) ||
                o.description.toLowerCase().contains(_query) ||
                o.startupName.toLowerCase().contains(_query);
          }).toList();
          final canLoadMore = _query.isEmpty && opportunities.length == _limit;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search opportunities',
                    ),
                    onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final category in OpportunityCategory.values)
                        CategoryFilterButton(
                          category: category,
                          selected: _category == category,
                          onTap: () => setState(() => _category = _category == category ? null : category),
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Text(
                    _category == null ? 'All opportunities' : '${_category!.value} opportunities',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No open opportunities match right now.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                )
              else
                SliverList.separated(
                  itemCount: filtered.length + (canLoadMore ? 1 : 0),
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 20, endIndent: 20),
                  itemBuilder: (context, index) {
                    if (index == filtered.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _limit += _pageSize),
                            child: const Text('Load more'),
                          ),
                        ),
                      );
                    }

                    final opportunity = filtered[index];
                    final isSaved = savedIds.contains(opportunity.id);

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      leading: CategoryIcon(category: opportunity.category),
                      title: Text(opportunity.title),
                      subtitle: Text(
                        '${opportunity.startupName} · ${opportunity.category.value} · ${opportunity.location.value}',
                      ),
                      trailing: IconButton(
                        icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                        tooltip: isSaved ? 'Remove bookmark' : 'Save',
                        onPressed: () => ref
                            .read(savedOpportunitiesControllerProvider.notifier)
                            .toggleSaved(opportunityId: opportunity.id, saved: !isSaved),
                      ),
                      onTap: () => context.pushNamed('opportunity-detail', pathParameters: {'id': opportunity.id}),
                    );
                  },
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          );
        },
      ),
    );
  }
}
