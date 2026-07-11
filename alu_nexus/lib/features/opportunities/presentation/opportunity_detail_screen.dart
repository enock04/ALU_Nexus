import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../../applications/application/application_providers.dart';
import '../../applications/presentation/widgets/application_status_chip.dart';
import '../application/discovery_providers.dart';
import '../application/opportunity_providers.dart';
import 'widgets/category_icon.dart';

class OpportunityDetailScreen extends ConsumerWidget {
  const OpportunityDetailScreen({super.key, required this.opportunityId});

  final String opportunityId;

  Future<void> _apply(BuildContext context, WidgetRef ref, {required String title, required String startupId}) async {
    final coverNote = await showDialog<String>(
      context: context,
      builder: (context) => _CoverNoteDialog(),
    );
    if (coverNote == null) return; // cancelled

    await ref.read(applicationControllerProvider.notifier).apply(
          opportunityId: opportunityId,
          opportunityTitle: title,
          startupId: startupId,
          coverNote: coverNote.isEmpty ? null : coverNote,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final opportunityAsync = ref.watch(opportunityByIdProvider(opportunityId));
    final savedIds = ref.watch(savedOpportunityIdsProvider);
    final myApplicationAsync = ref.watch(myApplicationForOpportunityProvider(opportunityId));
    final applyState = ref.watch(applicationControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Opportunity')),
      body: opportunityAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (opportunity) {
          if (opportunity == null) {
            return const ErrorView(message: 'This posting is no longer available.');
          }

          final isSaved = savedIds.contains(opportunity.id);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryIcon(category: opportunity.category, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(opportunity.title, style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 4),
                          Text(opportunity.startupName, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                      tooltip: isSaved ? 'Remove bookmark' : 'Save',
                      onPressed: () => ref
                          .read(savedOpportunitiesControllerProvider.notifier)
                          .toggleSaved(opportunityId: opportunity.id, saved: !isSaved),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(label: Text(opportunity.category.value)),
                    Chip(label: Text(opportunity.type.value)),
                    Chip(label: Text(opportunity.location.value)),
                    Chip(label: Text(opportunity.durationLabel)),
                  ],
                ),
                const SizedBox(height: 20),
                Text(opportunity.description),
                if (opportunity.skillsRequired.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Skills required', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final skill in opportunity.skillsRequired) Chip(label: Text(skill)),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                myApplicationAsync.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (error, _) => ErrorView(message: error.toString()),
                  data: (myApplication) {
                    if (myApplication != null) {
                      return Center(
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('You applied · ', style: Theme.of(context).textTheme.bodyMedium),
                                ApplicationStatusChip(status: myApplication.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Applied ${DateFormat.yMMMd().format(myApplication.appliedAt)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      );
                    }

                    if (opportunity.status != OpportunityStatus.open) {
                      return Text(
                        'This posting is no longer accepting applications.',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      );
                    }

                    return Column(
                      children: [
                        if (applyState.hasError) ...[
                          Text(
                            applyState.error.toString(),
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                        ],
                        ElevatedButton(
                          onPressed: applyState.isLoading
                              ? null
                              : () => _apply(context, ref, title: opportunity.title, startupId: opportunity.startupId),
                          child: applyState.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Apply'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CoverNoteDialog extends StatefulWidget {
  @override
  State<_CoverNoteDialog> createState() => _CoverNoteDialogState();
}

class _CoverNoteDialogState extends State<_CoverNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Apply'),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        decoration: const InputDecoration(labelText: 'Cover note (optional)'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Submit application'),
        ),
      ],
    );
  }
}
