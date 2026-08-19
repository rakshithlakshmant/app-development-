class Vital {
  final String id;
  final String patientId;
  final int? heartRate; // bpm
  final int? systolicBP; // mmHg
  final int? diastolicBP; // mmHg
  final double? spo2; // %
  final double? temperature; // °F
  final double? weight; // kg
  final String notes;
  final DateTime recordedAt;

  Vital({
    required this.id,
    required this.patientId,
    this.heartRate,
    this.systolicBP,
    this.diastolicBP,
    this.spo2,
    this.temperature,
    this.weight,
    this.notes = '',
    required this.recordedAt,
  });

  bool get hasBP => systolicBP != null && diastolicBP != null;
  String get bpDisplay => hasBP ? '$systolicBP/$diastolicBP mmHg' : '--';

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'heartRate': heartRate,
        'systolicBP': systolicBP,
        'diastolicBP': diastolicBP,
        'spo2': spo2,
        'temperature': temperature,
        'weight': weight,
        'notes': notes,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory Vital.fromJson(Map<String, dynamic> json) => Vital(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        heartRate: json['heartRate'] as int?,
        systolicBP: json['systolicBP'] as int?,
        diastolicBP: json['diastolicBP'] as int?,
        spo2: (json['spo2'] as num?)?.toDouble(),
        temperature: (json['temperature'] as num?)?.toDouble(),
        weight: (json['weight'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
        recordedAt: DateTime.tryParse(json['recordedAt'] ?? '') ?? DateTime.now(),
      );
}
