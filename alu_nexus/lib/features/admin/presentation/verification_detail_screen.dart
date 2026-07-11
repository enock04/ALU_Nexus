import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/startups/startup.dart';
import '../../startups/application/startup_providers.dart';

class VerificationDetailScreen extends ConsumerWidget {
  const VerificationDetailScreen({super.key, required this.startupId});

  final String startupId;

  Future<void> _decide(BuildContext context, WidgetRef ref, VerificationStatus status) async {
    final notes = await showDialog<String>(
      context: context,
      builder: (context) => _NotesDialog(status: status),
    );
    if (notes == null) return; // cancelled

    await ref.read(startupControllerProvider.notifier).review(
          startupId: startupId,
          status: status,
          notes: notes.isEmpty ? null : notes,
        );

    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startupAsync = ref.watch(startupByIdProvider(startupId));
    final actionState = ref.watch(startupControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Verification request')),
      body: startupAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (startup) {
          if (startup == null) return const ErrorView(message: 'This startup no longer exists.');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(startup.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(startup.category, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                Text(startup.description),
                if (startup.website != null) ...[
                  const SizedBox(height: 12),
                  Text('Website: ${startup.website}', style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: 4),
                Text(
                  'Submitted ${DateFormat.yMMMd().add_jm().format(startup.submittedAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                if (actionState.hasError) ...[
                  Text(
                    actionState.error.toString(),
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            actionState.isLoading ? null : () => _decide(context, ref, VerificationStatus.rejected),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            actionState.isLoading ? null : () => _decide(context, ref, VerificationStatus.approved),
                        child: const Text('Approve'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotesDialog extends StatefulWidget {
  const _NotesDialog({required this.status});

  final VerificationStatus status;

  @override
  State<_NotesDialog> createState() => _NotesDialogState();
}

class _NotesDialogState extends State<_NotesDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isApprove = widget.status == VerificationStatus.approved;
    return AlertDialog(
      title: Text(isApprove ? 'Approve startup' : 'Reject startup'),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: isApprove ? 'Notes (optional)' : 'Reason (shown to the founder)',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(isApprove ? 'Approve' : 'Reject'),
        ),
      ],
    );
  }
}
