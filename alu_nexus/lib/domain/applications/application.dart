enum ApplicationStatus {
  applied,
  underReview,
  interview,
  accepted,
  rejected,
  closed;

  String get value => switch (this) {
        ApplicationStatus.applied => 'applied',
        ApplicationStatus.underReview => 'under_review',
        ApplicationStatus.interview => 'interview',
        ApplicationStatus.accepted => 'accepted',
        ApplicationStatus.rejected => 'rejected',
        ApplicationStatus.closed => 'closed',
      };

  String get label => switch (this) {
        ApplicationStatus.applied => 'Applied',
        ApplicationStatus.underReview => 'Under review',
        ApplicationStatus.interview => 'Interview',
        ApplicationStatus.accepted => 'Accepted',
        ApplicationStatus.rejected => 'Rejected',
        ApplicationStatus.closed => 'Closed',
      };

  static ApplicationStatus fromValue(String value) => switch (value) {
        'applied' => ApplicationStatus.applied,
        'under_review' => ApplicationStatus.underReview,
        'interview' => ApplicationStatus.interview,
        'accepted' => ApplicationStatus.accepted,
        'rejected' => ApplicationStatus.rejected,
        'closed' => ApplicationStatus.closed,
        _ => throw ArgumentError('Unknown application status: $value'),
      };
}

class ApplicationStatusEvent {
  const ApplicationStatusEvent({required this.status, required this.at, this.note});

  final ApplicationStatus status;
  final DateTime at;
  final String? note;
}

/// Mirrors `applications/{id}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
///
/// [studentName]/[studentEmail]/[founderUid] are denormalized (same pattern
/// as `opportunities.startupName`). Two independent reasons: the first two
/// avoid needing read access to other users' `users/{uid}` docs, which the
/// security rules deliberately keep self-access-only; [founderUid] exists
/// so the founder's applicant-list *query* can check `founderUid ==
/// request.auth.uid` as a plain field comparison — Firestore's list-query
/// rules have a much stricter get()/exists() budget than single-document
/// rules, so the obvious `isApprovedFounderOf(startupId)` check (which
/// calls get()) works fine for single-doc create/update but silently
/// denies the whole list query.
class Application {
  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.studentId,
    required this.studentName,
    required this.studentEmail,
    required this.startupId,
    required this.founderUid,
    required this.status,
    required this.statusHistory,
    required this.appliedAt,
    required this.updatedAt,
    this.coverNote,
  });

  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String studentId;
  final String studentName;
  final String studentEmail;
  final String startupId;
  final String founderUid;
  final ApplicationStatus status;
  final List<ApplicationStatusEvent> statusHistory;
  final String? coverNote;
  final DateTime appliedAt;
  final DateTime updatedAt;
}
