import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/opportunities/opportunity.dart';
import '../../domain/opportunities/opportunity_repository.dart';

class FirestoreOpportunityRepository implements OpportunityRepository {
  FirestoreOpportunityRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _opportunities =>
      _firestore.collection(FirestorePaths.opportunities);

  @override
  String newId() => _opportunities.doc().id;

  @override
  Future<void> createOpportunity(Opportunity opportunity) =>
      _opportunities.doc(opportunity.id).set(_toMap(opportunity));

  @override
  Future<void> updateOpportunity(Opportunity opportunity) => _opportunities.doc(opportunity.id).update({
        'title': opportunity.title,
        'description': opportunity.description,
        'category': opportunity.category.value,
        'type': opportunity.type.value,
        'location': opportunity.location.value,
        'skillsRequired': opportunity.skillsRequired,
        'durationLabel': opportunity.durationLabel,
        'status': opportunity.status.value,
        'updatedAt': Timestamp.now(),
      });

  @override
  Future<void> setStatus({required String opportunityId, required OpportunityStatus status}) {
    return _opportunities.doc(opportunityId).update({
      'status': status.value,
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Future<void> deleteOpportunity(String opportunityId) => _opportunities.doc(opportunityId).delete();

  @override
  Stream<Opportunity?> watchOpportunity(String id) => _opportunities.doc(id).snapshots().map(_fromSnapshot);

  @override
  Stream<List<Opportunity>> watchByStartup(String startupId) {
    return _opportunities
        .where('startupId', isEqualTo: startupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Opportunity>().toList());
  }

  @override
  Stream<List<Opportunity>> watchOpen({OpportunityCategory? category, required int limit}) {
    Query<Map<String, dynamic>> query = _opportunities.where('status', isEqualTo: OpportunityStatus.open.value);
    if (category != null) {
      query = query.where('category', isEqualTo: category.value);
    }
    return query
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Opportunity>().toList());
  }

  Opportunity? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    return Opportunity(
      id: snapshot.id,
      startupId: data['startupId'] as String,
      startupName: data['startupName'] as String,
      title: data['title'] as String,
      description: data['description'] as String,
      category: OpportunityCategory.fromValue(data['category'] as String),
      type: OpportunityType.fromValue(data['type'] as String),
      location: OpportunityLocation.fromValue(data['location'] as String),
      skillsRequired: List<String>.from(data['skillsRequired'] as List? ?? const []),
      durationLabel: data['durationLabel'] as String,
      status: OpportunityStatus.fromValue(data['status'] as String),
      applicantCount: (data['applicantCount'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> _toMap(Opportunity opportunity) => {
        'startupId': opportunity.startupId,
        'startupName': opportunity.startupName,
        'title': opportunity.title,
        'description': opportunity.description,
        'category': opportunity.category.value,
        'type': opportunity.type.value,
        'location': opportunity.location.value,
        'skillsRequired': opportunity.skillsRequired,
        'durationLabel': opportunity.durationLabel,
        'status': opportunity.status.value,
        'applicantCount': opportunity.applicantCount,
        'createdAt': Timestamp.fromDate(opportunity.createdAt),
        'updatedAt': Timestamp.fromDate(opportunity.updatedAt),
      };
}
