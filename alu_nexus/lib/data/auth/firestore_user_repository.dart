import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/auth/app_user.dart';
import '../../domain/auth/user_repository.dart';

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository([FirebaseFirestore? firestore]) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users => _firestore.collection(FirestorePaths.users);

  @override
  Future<void> createUser(AppUser user) => _users.doc(user.uid).set(_toMap(user));

  @override
  Future<AppUser?> getUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return _fromSnapshot(snapshot);
  }

  @override
  Stream<AppUser?> watchUser(String uid) => _users.doc(uid).snapshots().map(_fromSnapshot);

  @override
  Future<void> linkStartup(String uid, String startupId) => _users.doc(uid).update({'startupId': startupId});

  @override
  Future<void> setOpportunitySaved({required String uid, required String opportunityId, required bool saved}) {
    return _users.doc(uid).update({
      'savedOpportunityIds':
          saved ? FieldValue.arrayUnion([opportunityId]) : FieldValue.arrayRemove([opportunityId]),
    });
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String name,
    String? bio,
    List<String>? skills,
    List<String>? interests,
  }) {
    return _users.doc(uid).update({
      'name': name,
      'bio': bio,
      'skills': ?skills,
      'interests': ?interests,
    });
  }

  AppUser? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return AppUser(
      uid: snapshot.id,
      role: UserRole.fromValue(data['role'] as String),
      name: data['name'] as String,
      email: data['email'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      photoUrl: data['photoUrl'] as String?,
      skills: List<String>.from(data['skills'] as List? ?? const []),
      interests: List<String>.from(data['interests'] as List? ?? const []),
      bio: data['bio'] as String?,
      savedOpportunityIds: List<String>.from(data['savedOpportunityIds'] as List? ?? const []),
      startupId: data['startupId'] as String?,
    );
  }

  Map<String, dynamic> _toMap(AppUser user) => {
        'role': user.role.value,
        'name': user.name,
        'email': user.email,
        'createdAt': Timestamp.fromDate(user.createdAt),
        if (user.photoUrl != null) 'photoUrl': user.photoUrl,
        'skills': user.skills,
        'interests': user.interests,
        if (user.bio != null) 'bio': user.bio,
        'savedOpportunityIds': user.savedOpportunityIds,
        if (user.startupId != null) 'startupId': user.startupId,
      };
}
