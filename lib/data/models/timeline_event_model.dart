import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

enum TimelineEventType {
  symptom,
  vital,
  medication,
  record,
  appointment,
  doctorBrief,
}

class TimelineEvent {
  final String id;
  final TimelineEventType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final String referenceId;
  final int? severity; // for symptoms
  final String? tag;

  TimelineEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.referenceId,
    this.severity,
    this.tag,
  });

  IconData get icon {
    switch (type) {
      case TimelineEventType.symptom:
        return Icons.healing_rounded;
      case TimelineEventType.vital:
        return Icons.monitor_heart_rounded;
      case TimelineEventType.medication:
        return Icons.medication_rounded;
      case TimelineEventType.record:
        return Icons.description_rounded;
      case TimelineEventType.appointment:
        return Icons.event_available_rounded;
      case TimelineEventType.doctorBrief:
        return Icons.assignment_turned_in_rounded;
    }
  }

  Color get color {
    switch (type) {
      case TimelineEventType.symptom:
        return severity != null ? AppColors.getSeverityColor(severity!) : AppColors.warning;
      case TimelineEventType.vital:
        return AppColors.secondary;
      case TimelineEventType.medication:
        return AppColors.accent;
      case TimelineEventType.record:
        return AppColors.info;
      case TimelineEventType.appointment:
        return const Color(0xFF8B5CF6); // Purple
      case TimelineEventType.doctorBrief:
        return AppColors.primary;
    }
  }

  String get typeLabel {
    switch (type) {
      case TimelineEventType.symptom:
        return 'Symptom Logged';
      case TimelineEventType.vital:
        return 'Vitals Recorded';
      case TimelineEventType.medication:
        return 'Medication';
      case TimelineEventType.record:
        return 'Document Added';
      case TimelineEventType.appointment:
        return 'Doctor Consult';
      case TimelineEventType.doctorBrief:
        return 'Doctor Brief Created';
    }
  }
}
