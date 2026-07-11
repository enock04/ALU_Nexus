import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../application/opportunity_providers.dart';
import 'widgets/category_icon.dart';

class MyOpportunitiesScreen extends ConsumerWidget {
  const MyOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunities = ref.watch(myOpportunitiesProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Your postings'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed('opportunity-new'),
        icon: const Icon(Icons.add),
        label: const Text('New posting'),
      ),
      body: opportunities.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (postings) {
          if (postings.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  "You haven't posted any opportunities yet.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: postings.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final posting = postings[index];
              return ListTile(
                leading: CategoryIcon(category: posting.category),
                title: Text(posting.title),
                subtitle: Text('${posting.category.value} · ${posting.applicantCount} applicant(s)'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatusChip(status: posting.status),
                    IconButton(
                      icon: const Icon(Icons.people_outline),
                      tooltip: 'View applicants',
                      onPressed: () =>
                          context.pushNamed('opportunity-applicants', pathParameters: {'id': posting.id}),
                    ),
                  ],
                ),
                onTap: () => context.pushNamed('opportunity-edit', pathParameters: {'id': posting.id}),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final OpportunityStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg, label) = switch (status) {
      OpportunityStatus.draft => (colors.surfaceMuted, colors.textSecondary, 'Draft'),
      OpportunityStatus.open => (colors.statusAcceptedBg, colors.statusAcceptedText, 'Open'),
      OpportunityStatus.closed => (colors.surfaceMuted, colors.textMuted, 'Closed'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      child: Text(label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
