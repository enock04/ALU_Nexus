import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/applications/application.dart';
import '../../../domain/opportunities/opportunity.dart';
import '../../applications/application/application_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../opportunities/application/opportunity_providers.dart';

/// A student's profile stats row — total applications, how many have moved
/// past "applied" (shortlisted), and how many were accepted. Derived from
/// [myApplicationsProvider]'s already-open stream rather than a second query.
final studentApplicationStatsProvider = Provider<({int total, int shortlisted, int accepted})>((ref) {
  final applications = ref.watch(myApplicationsProvider).valueOrNull ?? const <Application>[];
  final shortlisted = applications
      .where((a) =>
          a.status == ApplicationStatus.underReview ||
          a.status == ApplicationStatus.interview ||
          a.status == ApplicationStatus.accepted)
      .length;
  final accepted = applications.where((a) => a.status == ApplicationStatus.accepted).length;
  return (total: applications.length, shortlisted: shortlisted, accepted: accepted);
});

/// A founder's profile stats row — how many postings, how many currently
/// open, and total applicants across all of them (summing the same
/// denormalized `applicantCount` the postings list already displays).
final founderPostingStatsProvider = Provider<({int postings, int open, int applicants})>((ref) {
  final postings = ref.watch(myOpportunitiesProvider).valueOrNull ?? const <Opportunity>[];
  final open = postings.where((o) => o.status == OpportunityStatus.open).length;
  final applicants = postings.fold<int>(0, (sum, o) => sum + o.applicantCount);
  return (postings: postings.length, open: open, applicants: applicants);
});

final profileControllerProvider = AsyncNotifierProvider<ProfileController, void>(ProfileController.new);

class ProfileController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> updateProfile({
    required String name,
    String? bio,
    List<String>? skills,
    List<String>? interests,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUserId;
      if (uid == null) throw StateError('No signed-in user.');
      await ref.read(userRepositoryProvider).updateProfile(
            uid: uid,
            name: name,
            bio: bio,
            skills: skills,
            interests: interests,
          );
    });
  }
}
