class Appointment {
  final String id;
  final String patientId;
  final String doctorName;
  final String specialty;
  final DateTime dateTime;
  final String location;
  final String notes;
  final bool isCompleted;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorName,
    required this.specialty,
    required this.dateTime,
    required this.location,
    this.notes = '',
    this.isCompleted = false,
  });

  Appointment copyWith({
    String? id,
    String? patientId,
    String? doctorName,
    String? specialty,
    DateTime? dateTime,
    String? location,
    String? notes,
    bool? isCompleted,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorName: doctorName ?? this.doctorName,
      specialty: specialty ?? this.specialty,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'doctorName': doctorName,
        'specialty': specialty,
        'dateTime': dateTime.toIso8601String(),
        'location': location,
        'notes': notes,
        'isCompleted': isCompleted,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        doctorName: json['doctorName'] as String,
        specialty: json['specialty'] as String? ?? 'General Physician',
        dateTime: DateTime.tryParse(json['dateTime'] ?? '') ?? DateTime.now().add(const Duration(days: 1)),
        location: json['location'] as String? ?? 'Clinic',
        notes: json['notes'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
