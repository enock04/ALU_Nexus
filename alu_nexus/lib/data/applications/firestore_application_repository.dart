import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/firestore_paths.dart';
import '../../domain/applications/application.dart';
import '../../domain/applications/application_repository.dart';

class FirestoreApplicationRepository implements ApplicationRepository {
  FirestoreApplicationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _applications => _firestore.collection(FirestorePaths.applications);

  /// One doc per (opportunity, student) pair, so a student can never end up
  /// with two applications for the same posting and "have I applied?" is a
  /// single doc read rather than a query.
  @override
  String idFor({required String opportunityId, required String studentId}) => '${opportunityId}_$studentId';

  @override
  Future<void> submit(Application application) async {
    final applicationRef = _applications.doc(application.id);
    final opportunityRef = _firestore.collection(FirestorePaths.opportunities).doc(application.opportunityId);

    await _firestore.runTransaction((transaction) async {
      transaction.set(applicationRef, _toMap(application));
      transaction.update(opportunityRef, {
        'applicantCount': FieldValue.increment(1),
        'updatedAt': Timestamp.now(),
      });
    });
  }

  @override
  Future<void> updateStatus({required String applicationId, required ApplicationStatus status, String? note}) {
    final event = {
      'status': status.value,
      'at': Timestamp.now(),
      'note': ?note,
    };
    return _applications.doc(applicationId).update({
      'status': status.value,
      'statusHistory': FieldValue.arrayUnion([event]),
      'updatedAt': Timestamp.now(),
    });
  }

  @override
  Stream<Application?> watchMyApplication({required String opportunityId, required String studentId}) {
    return _applications.doc(idFor(opportunityId: opportunityId, studentId: studentId)).snapshots().map(
          _fromSnapshot,
        );
  }

  @override
  Stream<List<Application>> watchByStudent(String studentId) {
    return _applications
        .where('studentId', isEqualTo: studentId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Application>().toList());
  }

  @override
  Stream<List<Application>> watchByOpportunity({required String opportunityId, required String founderUid}) {
    return _applications
        .where('opportunityId', isEqualTo: opportunityId)
        .where('founderUid', isEqualTo: founderUid)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromSnapshot).whereType<Application>().toList());
  }

  Application? _fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data();
    if (data == null) return null;

    final history = (data['statusHistory'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((event) => ApplicationStatusEvent(
              status: ApplicationStatus.fromValue(event['status'] as String),
              at: (event['at'] as Timestamp).toDate(),
              note: event['note'] as String?,
            ))
        .toList();

    return Application(
      id: snapshot.id,
      opportunityId: data['opportunityId'] as String,
      opportunityTitle: data['opportunityTitle'] as String,
      studentId: data['studentId'] as String,
      studentName: data['studentName'] as String,
      studentEmail: data['studentEmail'] as String,
      startupId: data['startupId'] as String,
      founderUid: data['founderUid'] as String,
      status: ApplicationStatus.fromValue(data['status'] as String),
      statusHistory: history,
      coverNote: data['coverNote'] as String?,
      appliedAt: (data['appliedAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> _toMap(Application application) => {
        'opportunityId': application.opportunityId,
        'opportunityTitle': application.opportunityTitle,
        'studentId': application.studentId,
        'studentName': application.studentName,
        'studentEmail': application.studentEmail,
        'startupId': application.startupId,
        'founderUid': application.founderUid,
        'status': application.status.value,
        'statusHistory': [
          for (final event in application.statusHistory)
            {
              'status': event.status.value,
              'at': Timestamp.fromDate(event.at),
              if (event.note != null) 'note': event.note,
            },
        ],
        if (application.coverNote != null) 'coverNote': application.coverNote,
        'appliedAt': Timestamp.fromDate(application.appliedAt),
        'updatedAt': Timestamp.fromDate(application.updatedAt),
      };
}
