# ALU Nexus — architecture, Firestore schema, and design rationale

Phase 1 planning document. This is a working draft — sections here feed directly into the final technical report (architecture, schema, and justification sections) once the app is built and can be screenshotted.

## 1. Problem statement and ALU context

Two groups on campus are underserved by existing tools. ALU students looking for internship experience mostly compete for a small number of seats at established organizations, and have no structured way to find work with the startups forming inside their own ecosystem. At the same time, ALU's student-led startups and early-stage ventures need help across software development, design, marketing, operations, research, business analysis, content creation, and community management, but have no vetted channel to reach ALU talent — they fall back to WhatsApp groups and word of mouth, which do not scale and give students no way to verify an opportunity is legitimate.

ALU Nexus addresses this by acting as a closed, verified marketplace: only startups recognized within the ALU ecosystem can post opportunities, and only ALU students can apply. Verification is the feature that makes the rest of the product trustworthy — without it, this is a generic internship board; with it, it is specifically an ALU-ecosystem tool.

## 2. Roles and core workflows

Three roles share one codebase, differentiated by a `role` field on the user document and by route guards in the app:

- **Student** — discovers opportunities, applies, tracks application status, messages startups once interest is shown, gets notified on status changes.
- **Startup founder** — requests verification for their venture, and once approved, posts opportunities, reviews applicants, and messages them.
- **Admin** — reviews pending startup verification requests and approves or rejects them.

Why this shape, rather than a generic two-sided marketplace: the admin role exists specifically to gate who is allowed to post, which is the assignment's core differentiator ("only valid startups that are recognized at ALU will be allowed on the platform"). Every other workflow (posting, discovery, applying, tracking, messaging) is downstream of that gate.

## 3. System architecture

See `architecture_diagram.svg` / `architecture_diagram` widget above.

The app is split into four layers so that UI, state, and data access can change independently — important for a project that's explicitly graded on maintainability and scalability, not just working features.

1. **Presentation** — Flutter screens and widgets. No Firestore or business logic here; screens only read providers and call methods on notifiers.
2. **State** — Riverpod providers and `AsyncNotifier`/`Notifier` classes. Owns loading/error/data state for each feature and exposes it to the presentation layer.
3. **Domain** — repository interfaces and plain Dart models (`Opportunity`, `Application`, `StartupProfile`, etc.), independent of Firebase types. This is what keeps the app testable and swappable.
4. **Data** — concrete repository implementations that talk to Firebase Auth, Cloud Firestore, Cloud Storage, and Cloud Messaging.

### 3.1 Why Riverpod

Riverpod was chosen over BLoC/Cubit and plain Provider for three concrete reasons relevant to this app:

- Most of this app's state is a live Firestore query (opportunity lists, application status, chat, notifications). `StreamProvider` maps directly onto that without hand-written subscription management, and disposes the stream automatically when a screen is no longer watched.
- Riverpod providers are compile-time safe (no `BuildContext` lookups that can fail at runtime) and easy to override in tests — a repository can be swapped for a fake in a widget test without touching the widget tree.
- `family` and `autoDispose` modifiers let the same provider be parameterized per screen (e.g. `opportunitiesProvider(filter)`, `applicationStatusProvider(opportunityId)`) without a proliferation of near-duplicate BLoCs.

### 3.2 Real-time / dynamic update strategy

This directly satisfies the assignment's "real-time or dynamic updates" minimum requirement, and it needs to be demoable, not just implemented. Four screens are built on live streams rather than one-time fetches:

- Opportunity list — updates live when a startup publishes or closes a posting.
- Application tracker — updates live when a startup changes an applicant's status; this is the clearest single moment to demonstrate state propagating across the app in the demo video.
- Conversations/chat — new messages appear without a manual refresh.
- Notifications — new alerts appear as they're written by Cloud Functions or client-side triggers.

## 4. Firestore data model

See `firestore_schema_diagram.svg` / `firestore_schema_diagram` widget above for the relationship overview.

### 4.1 `users/{uid}`

| Field | Type | Notes |
|---|---|---|
| role | string | `student` \| `startup_founder` \| `admin` |
| name | string | |
| email | string | ALU email captured at signup |
| photoUrl | string? | |
| createdAt | timestamp | |
| skills | array\<string\> | students only |
| interests | array\<string\> | students only |
| bio | string? | students only |
| savedOpportunityIds | array\<string\> | students only, for bookmarking |
| startupId | string? | present only for startup founders, references `startups/{id}` |

### 4.2 `startups/{id}`

| Field | Type | Notes |
|---|---|---|
| name | string | |
| description | string | |
| logoUrl | string? | |
| founderUid | string | references `users/{uid}` |
| category | string | e.g. edtech, fintech, logistics |
| website | string? | |
| verificationStatus | string | `pending` \| `approved` \| `rejected` |
| verificationDocUrls | array\<string\> | Cloud Storage paths |
| submittedAt | timestamp | |
| reviewedBy | string? | admin uid |
| reviewedAt | timestamp? | |
| reviewNotes | string? | |

Only startups with `verificationStatus == approved` are allowed (via security rules, not just UI hiding) to write to `opportunities`.

### 4.3 `opportunities/{id}`

| Field | Type | Notes |
|---|---|---|
| startupId | string | |
| startupName | string | denormalized for list rendering without a join |
| title | string | |
| description | string | |
| category | string | Design / Engineering / Marketing / Data / Other |
| type | string | internship / volunteer / part-time |
| location | string | remote / on-campus |
| skillsRequired | array\<string\> | |
| durationLabel | string | e.g. "3 months", "4–6 hrs/week" |
| status | string | `draft` \| `open` \| `closed` |
| applicantCount | number | denormalized counter, updated via transaction/Cloud Function |
| createdAt | timestamp | |
| updatedAt | timestamp | |

Indexes: composite index on `(status, category, createdAt desc)` and `(status, createdAt desc)` to support the discovery/filter screen without collection scans.

### 4.4 `applications/{id}`

| Field | Type | Notes |
|---|---|---|
| opportunityId | string | |
| studentId | string | |
| startupId | string | denormalized, so a startup can query its inbound applications without joining through opportunities |
| status | string | `applied` \| `under_review` \| `interview` \| `accepted` \| `rejected` \| `closed` |
| statusHistory | array\<map\> | `{status, at, note}` — needed for the report's "why this workflow" narrative and for the UI's timeline view |
| coverNote | string? | |
| resumeUrl | string? | |
| appliedAt | timestamp | |
| updatedAt | timestamp | |

### 4.5 `conversations/{id}` and `conversations/{id}/messages/{id}`

| Field | Type | Notes |
|---|---|---|
| participantIds | array\<string\> | `[studentUid, founderUid]` |
| applicationId | string | links the chat back to a specific application |
| lastMessage | string | denormalized for inbox preview |
| lastMessageAt | timestamp | |

`messages` subcollection: `senderId`, `text`, `sentAt`, `readBy` (array).

### 4.6 `notifications/{id}`

| Field | Type | Notes |
|---|---|---|
| userId | string | recipient |
| type | string | `application_status` \| `new_message` \| `verification_result` \| `new_opportunity_match` |
| title | string | |
| body | string | |
| relatedId | string? | id of the application/conversation/startup that triggered it |
| read | boolean | |
| createdAt | timestamp | |

## 5. Security rules, high level

Full rules are written in Phase 3–4, but the design constraints are set now: students can only read/write their own `applications` and `users` documents; only the founder of a startup (or an admin) can write to that startup's `opportunities`; a `startups` write to `verificationStatus` is admin-only; `conversations` are readable only by their two `participantIds`. These constraints are what actually enforce "only valid startups can post" — the admin-approval UI is only a workflow on top of rules that would reject the write anyway.

## 6. Scalability considerations

- Denormalized fields (`startupName` on opportunities, `startupId` on applications, `applicantCount`) trade a small amount of write complexity for read queries that don't need joins — Firestore has no joins, so this is the standard pattern, not a shortcut.
- Composite indexes plus `.limit()` + `startAfter()` pagination keep the discovery screen's cost flat as the number of postings grows, instead of loading the whole collection.
- Feature-first folder structure (below) means a new feature — e.g. a recommendation engine — is a new folder with its own providers/repository, not a change scattered across existing files.

## 7. Folder structure

```
lib/
  core/            # theming, routing, constants, shared widgets, failures
  features/
    auth/
    onboarding/
    startups/
      verification/
    opportunities/
    applications/
    messaging/
    notifications/
    profile/
    admin/
  data/            # Firebase-facing repository implementations, per feature
  domain/          # models + repository interfaces, per feature
```

Each feature folder contains its own `presentation/`, `application/` (providers), and references the shared `domain/` + `data/` layers for that feature — this is what "modular and maintainable" means concretely for this project, and it's the structure the Code Quality rubric line is checking for.

## 8. Design decision justification (why, not just what)

- **Why gate on admin-approved verification rather than just an ALU email check on the founder** — an ALU email alone doesn't prove the venture is real or recognized; requiring a document upload plus a human approval step matches how the assignment frames the requirement ("recognized at ALU") and gives the admin role a genuine, demoable purpose rather than being decorative.
- **Why application tracking + notifications over other optional features** — the single biggest complaint students have about internship applications generally is silence after submitting; a visible status pipeline with notifications directly answers that, and it's also the single richest place to demonstrate real-time state propagation for the demo.
- **Why in-app messaging instead of relying on external tools** — once a startup shows interest, the fastest path to an interview is a direct channel; keeping it in-app (rather than students exchanging WhatsApp numbers) keeps the interaction inside the platform's data model, which is also what makes it demoable as "real-time updates" in a second, distinct way from application tracking.
- **Why Riverpod over BLoC for this specific app** — see §3.1. The deciding factor was that almost every screen's state is "a live Firestore query with loading/error/data," which is Riverpod's `StreamProvider` sweet spot, and BLoC's extra ceremony (events → bloc → state) doesn't buy much here since there's little complex event choreography.

## 9. Open questions to confirm before Phase 2 scaffolding

- Confirm Firebase project name/organization and whether the user already has a Firebase account, or whether one needs to be created.
- Confirm Android as the primary target device/emulator for the required "runs on emulator or physical device" check (iOS is optional if there's no Mac available).
