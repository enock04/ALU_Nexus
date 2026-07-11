import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/applications/firestore_application_repository.dart';
import '../../../domain/applications/application.dart';
import '../../../domain/applications/application_repository.dart';
import '../../../domain/notifications/app_notification.dart';
import '../../auth/application/auth_providers.dart';
import '../../notifications/application/notification_providers.dart';
import '../../startups/application/startup_providers.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) => FirestoreApplicationRepository());

/// The signed-in student's applications, newest first — their tracker.
final myApplicationsProvider = StreamProvider<List<Application>>((ref) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchByStudent(uid);
});

/// The signed-in student's application for one opportunity, or null —
/// drives the Apply button's applied/not-applied state.
final myApplicationForOpportunityProvider = StreamProvider.family<Application?, String>((ref, opportunityId) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(null);
  return ref.watch(applicationRepositoryProvider).watchMyApplication(opportunityId: opportunityId, studentId: uid);
});

/// All applicants for one of a founder's postings. Watches auth state
/// directly for the same reason [pendingVerificationsProvider] does (see
/// its doc comment) — a family provider has no other path back to
/// "recreate me when the signed-in user changes."
final applicationsForOpportunityProvider = StreamProvider.family<List<Application>, String>((ref, opportunityId) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return ref.watch(applicationRepositoryProvider).watchByOpportunity(opportunityId: opportunityId, founderUid: uid);
});

final applicationControllerProvider = AsyncNotifierProvider<ApplicationController, void>(ApplicationController.new);

class ApplicationController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> apply({
    required String opportunityId,
    required String opportunityTitle,
    required String startupId,
    String? coverNote,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final uid = ref.read(authRepositoryProvider).currentUserId;
      final student = ref.read(currentUserProfileProvider).valueOrNull;
      if (uid == null || student == null) throw StateError('No signed-in user.');

      // founderUid is denormalized onto the application (see Application's
      // doc comment) so the founder's applicant-list query never needs a
      // get() call — fetched here, once, at submit time.
      final startup = await ref.read(startupRepositoryProvider).getStartup(startupId);
      if (startup == null) throw StateError('Startup not found.');

      final repo = ref.read(applicationRepositoryProvider);
      final now = DateTime.now();

      await repo.submit(Application(
        id: repo.idFor(opportunityId: opportunityId, studentId: uid),
        opportunityId: opportunityId,
        opportunityTitle: opportunityTitle,
        studentId: uid,
        studentName: student.name,
        studentEmail: student.email,
        startupId: startupId,
        founderUid: startup.founderUid,
        status: ApplicationStatus.applied,
        statusHistory: [ApplicationStatusEvent(status: ApplicationStatus.applied, at: now)],
        coverNote: coverNote,
        appliedAt: now,
        updatedAt: now,
      ));
    });
  }

  Future<void> updateStatus({
    required Application application,
    required ApplicationStatus status,
    String? note,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(applicationRepositoryProvider).updateStatus(
            applicationId: application.id,
            status: status,
            note: note,
          );

      final notificationRepo = ref.read(notificationRepositoryProvider);
      await notificationRepo.create(AppNotification(
        id: notificationRepo.newId(),
        userId: application.studentId,
        type: NotificationType.applicationStatus,
        title: 'Application update: ${application.opportunityTitle}',
        body: 'Your application is now "${status.label}".',
        relatedId: application.id,
        read: false,
        createdAt: DateTime.now(),
      ));
    });
  }
}
