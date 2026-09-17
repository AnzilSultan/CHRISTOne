import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';

/// Maps campus domain states onto the shared [StatusBadge] vocabulary so
/// every screen colours the same state the same way.
extension ApplicationStatusBadge on ApplicationStatus {
  BadgeStatus get badge {
    switch (this) {
      case ApplicationStatus.pending:
        return BadgeStatus.pending;
      case ApplicationStatus.accepted:
        return BadgeStatus.accepted;
      case ApplicationStatus.rejected:
        return BadgeStatus.rejected;
      case ApplicationStatus.withdrawn:
        return BadgeStatus.closed;
    }
  }
}

extension ProjectStatusBadge on ProjectStatus {
  BadgeStatus get badge {
    switch (this) {
      case ProjectStatus.open:
        return BadgeStatus.open;
      case ProjectStatus.inProgress:
        return BadgeStatus.inProgress;
      case ProjectStatus.closed:
        return BadgeStatus.closed;
    }
  }
}

extension RegistrationStatusBadge on RegistrationStatus {
  BadgeStatus get badge {
    switch (this) {
      case RegistrationStatus.registered:
        return BadgeStatus.accepted;
      case RegistrationStatus.cancelled:
        return BadgeStatus.closed;
    }
  }
}

extension StipendLabel on Stipend {
  /// `Rs 5,000 per month`, `Rs 2,000 one-time` or `Unpaid`.
  String get label => isPaid ? '${amount.asCurrency} ${type.label}' : 'Unpaid';
}

extension EventFeeLabel on Event {
  String get feeLabel => isFree ? 'Free' : entryFee.asCurrency;

  /// `Open`, `Closed`, `Full` or `Past` for list badges.
  ({String label, BadgeStatus status}) get availabilityBadge {
    if (!isUpcoming()) return (label: 'Past', status: BadgeStatus.closed);
    if (isFull) return (label: 'Full', status: BadgeStatus.closed);
    if (!isRegistrationOpen || deadlinePassed()) {
      return (label: 'Closed', status: BadgeStatus.closed);
    }
    return (label: 'Open', status: BadgeStatus.open);
  }

  String get participantsLabel {
    final max = maxParticipants;
    if (max == null || max <= 0) return '$currentParticipants registered';
    return '$currentParticipants / $max registered';
  }
}
