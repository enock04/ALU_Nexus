import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/messaging/firestore_messaging_repository.dart';
import '../../../domain/applications/application.dart';
import '../../../domain/messaging/conversation.dart';
import '../../../domain/messaging/messaging_repository.dart';
import '../../../domain/notifications/app_notification.dart';
import '../../auth/application/auth_providers.dart';
import '../../notifications/application/notification_providers.dart';
import '../../startups/application/startup_providers.dart';

final messagingRepositoryProvider = Provider<MessagingRepository>((ref) => FirestoreMessagingRepository());

/// The signed-in user's conversations, most recently active first — backs
/// the shared inbox screen for both students and founders.
final conversationsForUserProvider = StreamProvider<List<Conversation>>((ref) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return ref.watch(messagingRepositoryProvider).watchConversationsForUser(uid);
});

/// A single conversation, live — backs the chat screen's header and its
/// recipient-lookup for [MessagingController.send]. Watches auth state
/// directly for the same dead-listener-safety reason as
/// [applicationsForOpportunityProvider] (see its doc comment).
final conversationByIdProvider = StreamProvider.family<Conversation?, String>((ref, conversationId) {
  ref.watch(authStateChangesProvider);
  return ref.watch(messagingRepositoryProvider).watchConversation(conversationId);
});

/// One conversation's messages, oldest first. Watches auth state directly
/// for the same dead-listener-safety reason as [applicationsForOpportunityProvider]
/// (see its doc comment) — a family provider has no other path back to
/// "recreate me when the signed-in user changes."
final messagesForConversationProvider = StreamProvider.family<List<ChatMessage>, String>((ref, conversationId) {
  ref.watch(authStateChangesProvider);
  return ref.watch(messagingRepositoryProvider).watchMessages(conversationId);
});

final messagingControllerProvider = AsyncNotifierProvider<MessagingController, void>(MessagingController.new);

class MessagingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Opens (creating if needed) the conversation tied to [application] and
  /// returns its id. Not routed through [state]: this only navigates on
  /// success, so there's no persistent loading/error UI to drive.
  Future<String> startConversation(Application application) async {
    final startup = await ref.read(startupRepositoryProvider).getStartup(application.startupId);
    final conversation = await ref.read(messagingRepositoryProvider).getOrCreateConversation(
          applicationId: application.id,
          studentId: application.studentId,
          founderUid: application.founderUid,
          studentName: application.studentName,
          startupName: startup?.name ?? application.opportunityTitle,
          opportunityTitle: application.opportunityTitle,
        );
    return conversation.id;
  }

  Future<void> send({
    required Conversation conversation,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(messagingRepositoryProvider).sendMessage(
            conversationId: conversation.id,
            senderId: senderId,
            text: text,
          );

      final recipientId = senderId == conversation.studentId ? conversation.founderUid : conversation.studentId;
      final notificationRepo = ref.read(notificationRepositoryProvider);
      await notificationRepo.create(AppNotification(
        id: notificationRepo.newId(),
        userId: recipientId,
        type: NotificationType.newMessage,
        title: 'New message: ${conversation.opportunityTitle}',
        body: '$senderName: $text',
        relatedId: conversation.id,
        read: false,
        createdAt: DateTime.now(),
      ));
    });
  }

  Future<void> markRead({required String conversationId, required String uid}) {
    return ref.read(messagingRepositoryProvider).markRead(conversationId: conversationId, uid: uid);
  }
}
