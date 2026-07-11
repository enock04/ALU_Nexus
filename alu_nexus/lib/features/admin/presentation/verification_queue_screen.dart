import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../startups/application/startup_providers.dart';

class VerificationQueueScreen extends ConsumerWidget {
  const VerificationQueueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(pendingVerificationsProvider);

    return Scaffold(
      appBar: const GradientAppBar(title: 'Verification queue'),
      body: pending.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (startups) {
          if (startups.isEmpty) {
            return Center(
              child: Text('No startups awaiting review.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: startups.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final startup = startups[index];
              return ListTile(
                title: Text(startup.name),
                subtitle: Text('${startup.category} · submitted ${DateFormat.yMMMd().format(startup.submittedAt)}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushNamed('admin-verification-detail', pathParameters: {'id': startup.id}),
              );
            },
          );
        },
      ),
    );
  }
}
