enum UserRole {
  citizen,
  volunteer,
  officer,
  admin,
}

enum ComplaintStatus {
  pending,
  verified,
  inProgress,
  resolved,
  escalated,
  disputed,
  rejected,
}

enum ComplaintCategory {
  water,
  sanitation,
  health,
  roads,
  electricity,
  agriculture,
  other,
}

enum Priority {
  low,
  medium,
  high,
  critical,
}

enum ActionType {
  created,
  verified,
  accepted,
  rejected,
  reassigned,
  requestedInfo,
  resolved,
  confirmed,
  disputed,
  escalated,
}

enum SyncStatus {
  pending,
  syncing,
  synced,
  failed,
}

enum NotificationType {
  statusUpdate,
  assignment,
  escalation,
  slaWarning,
  resolution,
  verification,
}

enum BadgeType {
  firstReporter,
  verifiedVoice,
  communityGuardian,
  crisisPreventer,
  fieldVerifier,
  accuracyChampion,
  rapidResponder,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.citizen:
        return 'Citizen';
      case UserRole.volunteer:
        return 'Volunteer';
      case UserRole.officer:
        return 'Officer';
      case UserRole.admin:
        return 'Admin';
    }
  }
}

extension ComplaintStatusExtension on ComplaintStatus {
  String get displayName {
    switch (this) {
      case ComplaintStatus.pending:
        return 'Pending';
      case ComplaintStatus.verified:
        return 'Verified';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.escalated:
        return 'Escalated';
      case ComplaintStatus.disputed:
        return 'Disputed';
      case ComplaintStatus.rejected:
        return 'Rejected';
    }
  }
}

extension ComplaintCategoryExtension on ComplaintCategory {
  String get displayName {
    switch (this) {
      case ComplaintCategory.water:
        return 'Water';
      case ComplaintCategory.sanitation:
        return 'Sanitation';
      case ComplaintCategory.health:
        return 'Health';
      case ComplaintCategory.roads:
        return 'Roads';
      case ComplaintCategory.electricity:
        return 'Electricity';
      case ComplaintCategory.agriculture:
        return 'Agriculture';
      case ComplaintCategory.other:
        return 'Other';
    }
  }
  
  String get icon {
    switch (this) {
      case ComplaintCategory.water:
        return '💧';
      case ComplaintCategory.sanitation:
        return '🚽';
      case ComplaintCategory.health:
        return '🏥';
      case ComplaintCategory.roads:
        return '🛣️';
      case ComplaintCategory.electricity:
        return '⚡';
      case ComplaintCategory.agriculture:
        return '🌾';
      case ComplaintCategory.other:
        return '📋';
    }
  }
}
