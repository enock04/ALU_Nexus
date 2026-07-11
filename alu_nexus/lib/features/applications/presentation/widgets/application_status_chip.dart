import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/applications/application.dart';

/// Shared status chip so the tracker (student), applicants list (founder),
/// and opportunity detail screen render application status identically.
class ApplicationStatusChip extends StatelessWidget {
  const ApplicationStatusChip({super.key, required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (bg, fg) = switch (status) {
      ApplicationStatus.applied => (colors.statusAppliedBg, colors.statusAppliedText),
      ApplicationStatus.underReview || ApplicationStatus.interview => (
          colors.statusReviewBg,
          colors.statusReviewText,
        ),
      ApplicationStatus.accepted => (colors.statusAcceptedBg, colors.statusAcceptedText),
      ApplicationStatus.rejected => (colors.statusRejectedBg, colors.statusRejectedText),
      ApplicationStatus.closed => (colors.statusAppliedBg, colors.textMuted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      child: Text(status.label, style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
