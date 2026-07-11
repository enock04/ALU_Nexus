enum VerificationStatus {
  pending,
  approved,
  rejected;

  String get value => switch (this) {
        VerificationStatus.pending => 'pending',
        VerificationStatus.approved => 'approved',
        VerificationStatus.rejected => 'rejected',
      };

  static VerificationStatus fromValue(String value) => switch (value) {
        'pending' => VerificationStatus.pending,
        'approved' => VerificationStatus.approved,
        'rejected' => VerificationStatus.rejected,
        _ => throw ArgumentError('Unknown verification status: $value'),
      };
}

/// Mirrors `startups/{id}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
class Startup {
  const Startup({
    required this.id,
    required this.name,
    required this.description,
    required this.founderUid,
    required this.category,
    required this.verificationStatus,
    required this.verificationDocUrls,
    required this.submittedAt,
    this.logoUrl,
    this.website,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewNotes,
  });

  final String id;
  final String name;
  final String description;
  final String? logoUrl;
  final String founderUid;
  final String category;
  final String? website;
  final VerificationStatus verificationStatus;
  final List<String> verificationDocUrls;
  final DateTime submittedAt;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewNotes;

  Startup copyWith({
    List<String>? verificationDocUrls,
    VerificationStatus? verificationStatus,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewNotes,
  }) {
    return Startup(
      id: id,
      name: name,
      description: description,
      founderUid: founderUid,
      category: category,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationDocUrls: verificationDocUrls ?? this.verificationDocUrls,
      submittedAt: submittedAt,
      logoUrl: logoUrl,
      website: website,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewNotes: reviewNotes ?? this.reviewNotes,
    );
  }
}
