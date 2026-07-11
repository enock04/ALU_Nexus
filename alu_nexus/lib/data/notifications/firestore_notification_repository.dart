import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/notifications/app_notification.dart';
import '../../domain/notifications/notification_repository.dart';

class FirestoreNotificationRepository implements NotificationRepository {
  FirestoreNotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications => _firestore.collection(FirestorePaths.notifications);

  @override
  String newId() => _notifications.doc().id;

  @override
  Future<void> create(AppNotification notification) => _notifications.doc(notification.id).set(_toMap(notification));

  @override
  Future<void> markRead(String notificationId) => _notifications.doc(notificationId).update({'read': true});

  @override
  Stream<List<AppNotification>> watchForUser(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<AppNotification>().toList());
  }

  AppNotification? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return AppNotification(
      id: snapshot.id,
      userId: data['userId'] as String,
      type: NotificationType.fromValue(data['type'] as String),
      title: data['title'] as String,
      body: data['body'] as String,
      relatedId: data['relatedId'] as String?,
      read: data['read'] as bool,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> _toMap(AppNotification notification) => {
        'userId': notification.userId,
        'type': notification.type.value,
        'title': notification.title,
        'body': notification.body,
        'relatedId': ?notification.relatedId,
        'read': notification.read,
        'createdAt': Timestamp.fromDate(notification.createdAt),
      };
}
