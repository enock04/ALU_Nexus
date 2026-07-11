enum OpportunityCategory {
  design,
  engineering,
  marketing,
  data,
  other;

  String get value => switch (this) {
        OpportunityCategory.design => 'Design',
        OpportunityCategory.engineering => 'Engineering',
        OpportunityCategory.marketing => 'Marketing',
        OpportunityCategory.data => 'Data',
        OpportunityCategory.other => 'Other',
      };

  static OpportunityCategory fromValue(String value) => switch (value) {
        'Design' => OpportunityCategory.design,
        'Engineering' => OpportunityCategory.engineering,
        'Marketing' => OpportunityCategory.marketing,
        'Data' => OpportunityCategory.data,
        'Other' => OpportunityCategory.other,
        _ => throw ArgumentError('Unknown opportunity category: $value'),
      };
}

enum OpportunityType {
  internship,
  volunteer,
  partTime;

  String get value => switch (this) {
        OpportunityType.internship => 'internship',
        OpportunityType.volunteer => 'volunteer',
        OpportunityType.partTime => 'part-time',
      };

  static OpportunityType fromValue(String value) => switch (value) {
        'internship' => OpportunityType.internship,
        'volunteer' => OpportunityType.volunteer,
        'part-time' => OpportunityType.partTime,
        _ => throw ArgumentError('Unknown opportunity type: $value'),
      };
}

enum OpportunityLocation {
  remote,
  onCampus;

  String get value => switch (this) {
        OpportunityLocation.remote => 'remote',
        OpportunityLocation.onCampus => 'on-campus',
      };

  static OpportunityLocation fromValue(String value) => switch (value) {
        'remote' => OpportunityLocation.remote,
        'on-campus' => OpportunityLocation.onCampus,
        _ => throw ArgumentError('Unknown opportunity location: $value'),
      };
}

enum OpportunityStatus {
  draft,
  open,
  closed;

  String get value => switch (this) {
        OpportunityStatus.draft => 'draft',
        OpportunityStatus.open => 'open',
        OpportunityStatus.closed => 'closed',
      };

  static OpportunityStatus fromValue(String value) => switch (value) {
        'draft' => OpportunityStatus.draft,
        'open' => OpportunityStatus.open,
        'closed' => OpportunityStatus.closed,
        _ => throw ArgumentError('Unknown opportunity status: $value'),
      };
}

/// Mirrors `opportunities/{id}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
class Opportunity {
  const Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.location,
    required this.skillsRequired,
    required this.durationLabel,
    required this.status,
    required this.applicantCount,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String startupId;
  final String startupName;
  final String title;
  final String description;
  final OpportunityCategory category;
  final OpportunityType type;
  final OpportunityLocation location;
  final List<String> skillsRequired;
  final String durationLabel;
  final OpportunityStatus status;
  final int applicantCount;
  final DateTime createdAt;
  final DateTime updatedAt;
}
