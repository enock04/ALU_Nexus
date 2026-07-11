import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/startups/startup.dart';
import '../../domain/startups/startup_repository.dart';

class FirestoreStartupRepository implements StartupRepository {
  FirestoreStartupRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _startups => _firestore.collection(FirestorePaths.startups);

  @override
  String newId() => _startups.doc().id;

  @override
  Future<void> createStartup(Startup startup) => _startups.doc(startup.id).set(_toMap(startup));

  @override
  Future<Startup?> getStartup(String id) async {
    final snapshot = await _startups.doc(id).get();
    return _fromSnapshot(snapshot);
  }

  @override
  Stream<Startup?> watchStartup(String id) => _startups.doc(id).snapshots().map(_fromSnapshot);

  @override
  Stream<List<Startup>> watchPendingVerifications() {
    return _startups
        .where('verificationStatus', isEqualTo: VerificationStatus.pending.value)
        .orderBy('submittedAt')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Startup>().toList());
  }

  @override
  Future<void> updateDetails({
    required String startupId,
    required String name,
    required String description,
    required String category,
    String? website,
    bool resubmit = false,
  }) {
    return _startups.doc(startupId).update({
      'name': name,
      'description': description,
      'category': category,
      'website': website,
      if (resubmit) ...{
        'verificationStatus': VerificationStatus.pending.value,
        'submittedAt': Timestamp.now(),
      },
    });
  }

  @override
  Future<void> review({
    required String startupId,
    required String adminUid,
    required VerificationStatus status,
    String? notes,
  }) {
    return _startups.doc(startupId).update({
      'verificationStatus': status.value,
      'reviewedBy': adminUid,
      'reviewedAt': Timestamp.now(),
      'reviewNotes': notes,
    });
  }

  Startup? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return Startup(
      id: snapshot.id,
      name: data['name'] as String,
      description: data['description'] as String,
      founderUid: data['founderUid'] as String,
      category: data['category'] as String,
      verificationStatus: VerificationStatus.fromValue(data['verificationStatus'] as String),
      verificationDocUrls: List<String>.from(data['verificationDocUrls'] as List? ?? const []),
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      logoUrl: data['logoUrl'] as String?,
      website: data['website'] as String?,
      reviewedBy: data['reviewedBy'] as String?,
      reviewedAt: (data['reviewedAt'] as Timestamp?)?.toDate(),
      reviewNotes: data['reviewNotes'] as String?,
    );
  }

  Map<String, dynamic> _toMap(Startup startup) => {
        'name': startup.name,
        'description': startup.description,
        'founderUid': startup.founderUid,
        'category': startup.category,
        'verificationStatus': startup.verificationStatus.value,
        'verificationDocUrls': startup.verificationDocUrls,
        'submittedAt': Timestamp.fromDate(startup.submittedAt),
        if (startup.logoUrl != null) 'logoUrl': startup.logoUrl,
        if (startup.website != null) 'website': startup.website,
        if (startup.reviewedBy != null) 'reviewedBy': startup.reviewedBy,
        if (startup.reviewedAt != null) 'reviewedAt': Timestamp.fromDate(startup.reviewedAt!),
        if (startup.reviewNotes != null) 'reviewNotes': startup.reviewNotes,
      };
}
