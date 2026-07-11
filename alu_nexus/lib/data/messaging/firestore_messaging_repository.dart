import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/messaging/conversation.dart';
import '../../domain/messaging/messaging_repository.dart';

class FirestoreMessagingRepository implements MessagingRepository {
  FirestoreMessagingRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _conversations => _firestore.collection(FirestorePaths.conversations);

  CollectionReference<Map<String, dynamic>> _messages(String conversationId) =>
      _conversations.doc(conversationId).collection(FirestorePaths.messagesSubcollection);

  @override
  String conversationIdFor(String applicationId) => applicationId;

  @override
  Future<Conversation> getOrCreateConversation({
    required String applicationId,
    required String studentId,
    required String founderUid,
    required String studentName,
    required String startupName,
    required String opportunityTitle,
  }) async {
    final ref = _conversations.doc(conversationIdFor(applicationId));
    final existing = _fromSnapshot(await ref.get());
    if (existing != null) return existing;

    // lastMessageAt is set to createdAt (rather than left unset) so a
    // brand-new, still-empty conversation is still included in the inbox's
    // `orderBy('lastMessageAt')` query — Firestore excludes documents that
    // are missing an orderBy field entirely.
    final now = DateTime.now();
    final conversation = Conversation(
      id: ref.id,
      applicationId: applicationId,
      studentId: studentId,
      founderUid: founderUid,
      studentName: studentName,
      startupName: startupName,
      opportunityTitle: opportunityTitle,
      createdAt: now,
      lastMessageAt: now,
    );
    await ref.set(_toMap(conversation));
    return conversation;
  }

  @override
  Future<void> sendMessage({required String conversationId, required String senderId, required String text}) async {
    final conversationRef = _conversations.doc(conversationId);
    final messageRef = _messages(conversationId).doc();
    final now = Timestamp.now();

    await _firestore.runTransaction((transaction) async {
      transaction.set(messageRef, {
        'senderId': senderId,
        'text': text,
        'sentAt': now,
        'readBy': [senderId],
      });
      transaction.update(conversationRef, {
        'lastMessage': text,
        'lastMessageAt': now,
      });
    });
  }

  @override
  Future<void> markRead({required String conversationId, required String uid}) async {
    final all = await _messages(conversationId).get();
    final batch = _firestore.batch();
    var hasUpdates = false;
    for (final doc in all.docs) {
      final data = doc.data();
      final senderId = data['senderId'] as String;
      final readBy = List<String>.from(data['readBy'] as List? ?? const []);
      if (senderId != uid && !readBy.contains(uid)) {
        hasUpdates = true;
        batch.update(doc.reference, {
          'readBy': FieldValue.arrayUnion([uid]),
        });
      }
    }
    if (hasUpdates) await batch.commit();
  }

  @override
  Stream<Conversation?> watchConversation(String id) {
    return _conversations.doc(id).snapshots().map(_fromSnapshot);
  }

  @override
  Stream<List<Conversation>> watchConversationsForUser(String uid) {
    return _conversations
        .where('participantIds', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Conversation>().toList());
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String conversationId) {
    return _messages(conversationId)
        .orderBy('sentAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_messageFromSnapshot).whereType<ChatMessage>().toList());
  }

  Conversation? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return Conversation(
      id: snapshot.id,
      applicationId: data['applicationId'] as String,
      studentId: data['studentId'] as String,
      founderUid: data['founderUid'] as String,
      studentName: data['studentName'] as String,
      startupName: data['startupName'] as String,
      opportunityTitle: data['opportunityTitle'] as String,
      lastMessage: data['lastMessage'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastMessageAt: (data['lastMessageAt'] as Timestamp).toDate(),
    );
  }

  ChatMessage? _messageFromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return ChatMessage(
      id: snapshot.id,
      senderId: data['senderId'] as String,
      text: data['text'] as String,
      sentAt: (data['sentAt'] as Timestamp).toDate(),
      readBy: List<String>.from(data['readBy'] as List? ?? const []),
    );
  }

  Map<String, dynamic> _toMap(Conversation conversation) => {
        'applicationId': conversation.applicationId,
        'studentId': conversation.studentId,
        'founderUid': conversation.founderUid,
        'participantIds': conversation.participantIds,
        'studentName': conversation.studentName,
        'startupName': conversation.startupName,
        'opportunityTitle': conversation.opportunityTitle,
        if (conversation.lastMessage != null) 'lastMessage': conversation.lastMessage,
        'createdAt': Timestamp.fromDate(conversation.createdAt),
        'lastMessageAt': Timestamp.fromDate(conversation.lastMessageAt),
      };
}
