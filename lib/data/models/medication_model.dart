class Medication {
  final String id;
  final String patientId;
  final String name;
  final String dosage; // e.g. "500 mg", "1 tablet"
  final String frequency; // e.g. "Once daily", "Twice daily", "As needed"
  final List<String> timesOfDay; // e.g. ["09:00 AM", "09:00 PM"]
  final DateTime startDate;
  final DateTime? endDate;
  final String instructions; // e.g. "Take after food"
  final Map<String, String> logs; // Key: "yyyy-MM-dd_time", Value: 'taken', 'missed', 'upcoming'

  Medication({
    required this.id,
    required this.patientId,
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.timesOfDay,
    required this.startDate,
    this.endDate,
    this.instructions = '',
    Map<String, String>? logs,
  }) : logs = logs ?? {};

  Medication copyWith({
    String? id,
    String? patientId,
    String? name,
    String? dosage,
    String? frequency,
    List<String>? timesOfDay,
    DateTime? startDate,
    DateTime? endDate,
    String? instructions,
    Map<String, String>? logs,
  }) {
    return Medication(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      timesOfDay: timesOfDay ?? this.timesOfDay,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      instructions: instructions ?? this.instructions,
      logs: logs ?? Map.from(this.logs),
    );
  }

  String getTodayStatus(String timeSlot) {
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_$timeSlot';
    return logs[todayKey] ?? 'upcoming';
  }

  Medication withStatusUpdated(String timeSlot, String status) {
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_$timeSlot';
    final updatedLogs = Map<String, String>.from(logs);
    updatedLogs[todayKey] = status;
    return copyWith(logs: updatedLogs);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'name': name,
        'dosage': dosage,
        'frequency': frequency,
        'timesOfDay': timesOfDay,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'instructions': instructions,
        'logs': logs,
      };

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        name: json['name'] as String,
        dosage: json['dosage'] as String,
        frequency: json['frequency'] as String? ?? 'Once daily',
        timesOfDay: List<String>.from(json['timesOfDay'] ?? ['09:00 AM']),
        startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
        endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate']) : null,
        instructions: json['instructions'] as String? ?? '',
        logs: Map<String, String>.from(json['logs'] ?? {}),
      );
}
