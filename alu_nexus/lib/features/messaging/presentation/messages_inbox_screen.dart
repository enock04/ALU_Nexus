import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/gradient_app_bar.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/messaging/conversation.dart';
import '../../auth/application/auth_providers.dart';
import '../application/messaging_providers.dart';

/// Shared inbox for both roles: a student sees the startup's name per row,
/// a founder sees the applicant's name — same data, read from opposite
/// sides of [Conversation.participantIds].
///
/// Used both as a bottom-nav tab (no back button needed) and as a pushed
/// route from the Profile screen's "Messages" menu item (where Flutter's
/// default `AppBar` automatically shows a back button because there's a
/// page to pop back to) — deliberately no custom `leading` override, so it
/// adapts correctly to either context.
class MessagesInboxScreen extends ConsumerWidget {
  const MessagesInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(conversationsForUserProvider);
    final myUid = ref.watch(authStateChangesProvider).valueOrNull;

    return Scaffold(
      appBar: const GradientAppBar(title: 'Messages'),
      body: conversationsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (conversations) {
          if (conversations.isEmpty) {
            return Center(
              child: Text('No conversations yet.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }

          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final isStudent = myUid == conversation.studentId;
              final peerName = isStudent ? conversation.startupName : conversation.studentName;

              return ListTile(
                title: Text(peerName),
                subtitle: Text(
                  '${conversation.opportunityTitle}\n${conversation.lastMessage ?? 'No messages yet'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: true,
                trailing: Text(
                  DateFormat.MMMd().format(conversation.lastMessageAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                onTap: () => context.pushNamed('conversation', pathParameters: {'id': conversation.id}),
              );
            },
          );
        },
      ),
    );
  }
}
