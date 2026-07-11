import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/messaging/conversation.dart';
import '../../auth/application/auth_providers.dart';
import '../application/messaging_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _textController = TextEditingController();
  String? _lastMarkedReadFor;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _markReadIfNeeded(List<String> messageIds) {
    final myUid = ref.read(authStateChangesProvider).valueOrNull;
    final key = messageIds.join(',');
    if (myUid == null || key == _lastMarkedReadFor) return;
    _lastMarkedReadFor = key;
    ref.read(messagingControllerProvider.notifier).markRead(conversationId: widget.conversationId, uid: myUid);
  }

  Future<void> _send(Conversation conversation) async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final myUid = ref.read(authStateChangesProvider).valueOrNull;
    final myName = ref.read(currentUserProfileProvider).valueOrNull?.name;
    if (myUid == null || myName == null) return;

    _textController.clear();
    await ref
        .read(messagingControllerProvider.notifier)
        .send(conversation: conversation, senderId: myUid, senderName: myName, text: text);
  }

  @override
  Widget build(BuildContext context) {
    final conversationAsync = ref.watch(conversationByIdProvider(widget.conversationId));
    final messagesAsync = ref.watch(messagesForConversationProvider(widget.conversationId));
    final myUid = ref.watch(authStateChangesProvider).valueOrNull;
    final actionState = ref.watch(messagingControllerProvider);

    ref.listen(messagesForConversationProvider(widget.conversationId), (previous, next) {
      final messages = next.valueOrNull;
      if (messages != null) _markReadIfNeeded(messages.map((m) => m.id).toList());
    });

    return conversationAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(body: ErrorView(message: error.toString())),
      data: (conversation) {
        if (conversation == null) {
          return const Scaffold(body: Center(child: Text('Conversation not found.')));
        }

        final isStudent = myUid == conversation.studentId;
        final peerName = isStudent ? conversation.startupName : conversation.studentName;

        return Scaffold(
          appBar: AppBar(
            title: Text(peerName),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(20),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  conversation.opportunityTitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: messagesAsync.when(
                  loading: () => const LoadingView(),
                  error: (error, _) => ErrorView(message: error.toString()),
                  data: (messages) {
                    if (messages.isEmpty) {
                      return Center(
                        child: Text('No messages yet — say hello.', style: Theme.of(context).textTheme.bodyMedium),
                      );
                    }

                    return ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[messages.length - 1 - index];
                        final isMine = message.senderId == myUid;
                        return Align(
                          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: isMine ? AppColors.gradientStart : context.colors.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  message.text,
                                  style: TextStyle(color: isMine ? Colors.white : context.colors.textPrimary),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat.jm().format(message.sentAt),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isMine ? Colors.white70 : context.colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: const InputDecoration(hintText: 'Message'),
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(conversation),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: actionState.isLoading ? null : () => _send(conversation),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
