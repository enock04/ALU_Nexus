import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/applications/application.dart';
import '../../messaging/application/messaging_providers.dart';
import '../application/application_providers.dart';
import 'widgets/application_status_chip.dart';

class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({super.key, required this.opportunityId});

  final String opportunityId;

  Future<void> _openConversation(BuildContext context, WidgetRef ref, Application application) async {
    final conversationId = await ref.read(messagingControllerProvider.notifier).startConversation(application);
    if (!context.mounted) return;
    context.pushNamed('conversation', pathParameters: {'id': conversationId});
  }

  Future<void> _changeStatus(BuildContext context, WidgetRef ref, Application application) async {
    final target = await showMenu<ApplicationStatus>(
      context: context,
      position: const RelativeRect.fromLTRB(0, 0, 0, 0),
      items: [
        for (final status in ApplicationStatus.values)
          if (status != application.status) PopupMenuItem(value: status, child: Text('Mark as ${status.label}')),
      ],
    );
    if (target == null) return;
    if (!context.mounted) return;

    final note = await showDialog<String>(
      context: context,
      builder: (context) => _NoteDialog(status: target),
    );
    if (note == null) return; // cancelled

    await ref.read(applicationControllerProvider.notifier).updateStatus(
          application: application,
          status: target,
          note: note.isEmpty ? null : note,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationsAsync = ref.watch(applicationsForOpportunityProvider(opportunityId));
    final actionState = ref.watch(applicationControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: applicationsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (applications) {
          if (applications.isEmpty) {
            return Center(
              child: Text('No applicants yet.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: applications.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final application = applications[index];
              return ListTile(
                title: Text(application.studentName),
                subtitle: Text(
                  application.coverNote?.isNotEmpty == true
                      ? application.coverNote!
                      : application.studentEmail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ApplicationStatusChip(status: application.status),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline),
                      tooltip: 'Message',
                      onPressed: () => _openConversation(context, ref, application),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_vert),
                      onPressed: actionState.isLoading ? null : () => _changeStatus(context, ref, application),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.status});

  final ApplicationStatus status;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Mark as ${widget.status.label}'),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Note to applicant (optional)'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
