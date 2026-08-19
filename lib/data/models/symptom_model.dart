class Symptom {
  final String id;
  final String patientId;
  final String name;
  final String category; // 'General', 'Respiratory', 'Digestive', 'Pain', 'Sleep', 'Skin', 'Mental wellbeing', 'Other'
  final DateTime startDate;
  final String duration; // e.g. "3 days", "1 week"
  final int severity; // 1 to 10
  final String frequency; // 'Constant', 'Intermittent', 'Occasional'
  final String trend; // 'Improving', 'Stable', 'Worsening'
  final String trigger; // Context or trigger
  final String notes;
  final DateTime loggedAt;

  Symptom({
    required this.id,
    required this.patientId,
    required this.name,
    required this.category,
    required this.startDate,
    required this.duration,
    required this.severity,
    required this.frequency,
    required this.trend,
    required this.trigger,
    required this.notes,
    required this.loggedAt,
  });

  Symptom copyWith({
    String? id,
    String? patientId,
    String? name,
    String? category,
    DateTime? startDate,
    String? duration,
    int? severity,
    String? frequency,
    String? trend,
    String? trigger,
    String? notes,
    DateTime? loggedAt,
  }) {
    return Symptom(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      name: name ?? this.name,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      duration: duration ?? this.duration,
      severity: severity ?? this.severity,
      frequency: frequency ?? this.frequency,
      trend: trend ?? this.trend,
      trigger: trigger ?? this.trigger,
      notes: notes ?? this.notes,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'name': name,
        'category': category,
        'startDate': startDate.toIso8601String(),
        'duration': duration,
        'severity': severity,
        'frequency': frequency,
        'trend': trend,
        'trigger': trigger,
        'notes': notes,
        'loggedAt': loggedAt.toIso8601String(),
      };

  factory Symptom.fromJson(Map<String, dynamic> json) => Symptom(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        name: json['name'] as String,
        category: json['category'] as String? ?? 'General',
        startDate: DateTime.tryParse(json['startDate'] ?? '') ?? DateTime.now(),
        duration: json['duration'] as String? ?? '1 day',
        severity: json['severity'] as int? ?? 5,
        frequency: json['frequency'] as String? ?? 'Intermittent',
        trend: json['trend'] as String? ?? 'Stable',
        trigger: json['trigger'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        loggedAt: DateTime.tryParse(json['loggedAt'] ?? '') ?? DateTime.now(),
      );
}
