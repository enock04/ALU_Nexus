import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/applications/application.dart';
import '../../messaging/application/messaging_providers.dart';
import '../application/application_providers.dart';
import 'widgets/application_status_chip.dart';

enum _ApplicationsFilter { all, applied, interview, accepted }

/// The student's application tracker — the app's clearest real-time demo:
/// when a founder changes an applicant's status, this list updates live
/// with no refresh (see docs/Phase1_Architecture_and_Firestore_Schema.md §3.2).
class MyApplicationsScreen extends ConsumerStatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  ConsumerState<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends ConsumerState<MyApplicationsScreen> {
  _ApplicationsFilter _filter = _ApplicationsFilter.all;

  Future<void> _openConversation(BuildContext context, WidgetRef ref, Application application) async {
    final conversationId = await ref.read(messagingControllerProvider.notifier).startConversation(application);
    if (!context.mounted) return;
    context.pushNamed('conversation', pathParameters: {'id': conversationId});
  }

  void _showHistory(BuildContext context, Application application) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(application.opportunityTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              for (final event in application.statusHistory.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ApplicationStatusChip(status: event.status),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat.yMMMd().add_jm().format(event.at)),
                            if (event.note != null) Text(event.note!, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _matches(Application application) => switch (_filter) {
        _ApplicationsFilter.all => true,
        _ApplicationsFilter.applied => application.status == ApplicationStatus.applied,
        _ApplicationsFilter.interview => application.status == ApplicationStatus.interview ||
            application.status == ApplicationStatus.underReview,
        _ApplicationsFilter.accepted => application.status == ApplicationStatus.accepted,
      };

  @override
  Widget build(BuildContext context) {
    final applicationsAsync = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Your applications'),
      body: applicationsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (applications) {
          if (applications.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  "You haven't applied to anything yet.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }

          final filtered = applications.where(_matches).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final filter in _ApplicationsFilter.values) ...[
                        ChoiceChip(
                          label: Text(switch (filter) {
                            _ApplicationsFilter.all => 'All',
                            _ApplicationsFilter.applied => 'Applied',
                            _ApplicationsFilter.interview => 'Interview',
                            _ApplicationsFilter.accepted => 'Accepted',
                          }),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text('No applications in this stage.', style: Theme.of(context).textTheme.bodyMedium),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final application = filtered[index];
                          return ListTile(
                            title: Text(application.opportunityTitle),
                            subtitle: Text('Applied ${DateFormat.yMMMd().format(application.appliedAt)}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ApplicationStatusChip(status: application.status),
                                IconButton(
                                  icon: const Icon(Icons.chat_bubble_outline),
                                  tooltip: 'Message',
                                  onPressed: () => _openConversation(context, ref, application),
                                ),
                              ],
                            ),
                            onTap: () => _showHistory(context, application),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
