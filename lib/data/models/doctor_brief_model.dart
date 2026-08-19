import '../models/symptom_model.dart';
import '../models/vital_model.dart';
import '../models/medication_model.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/constants/app_strings.dart';

class DoctorBrief {
  final String id;
  final String patientId;
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String bloodGroup;
  final List<String> allergies;
  final List<String> chronicConditions;
  final String mainConcern;
  final List<Symptom> symptoms;
  final List<Vital> vitals;
  final List<Medication> medications;
  final List<String> questionsForDoctor;
  final String additionalNotes;
  final DateTime generatedAt;

  DoctorBrief({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.bloodGroup,
    required this.allergies,
    required this.chronicConditions,
    required this.mainConcern,
    required this.symptoms,
    required this.vitals,
    required this.medications,
    required this.questionsForDoctor,
    this.additionalNotes = '',
    required this.generatedAt,
  });

  /// Generate a clean clinical text presentation ready for Clipboard and Native Share
  String toShareableText() {
    final buffer = StringBuffer();
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln('          CAREBRIDGE DOCTOR BRIEF       ');
    buffer.writeln('    Personal Health Consultation Summary');
    buffer.writeln('═══════════════════════════════════════');
    buffer.writeln();
    buffer.writeln('📅 Generated: ${DateFormatter.formatDateTime(generatedAt)}');
    buffer.writeln();
    buffer.writeln('👤 PATIENT PROFILE');
    buffer.writeln('• Name: $patientName');
    buffer.writeln('• Age / Gender: $patientAge yrs, $patientGender');
    buffer.writeln('• Blood Group: $bloodGroup');
    buffer.writeln('• Known Allergies: ${allergies.isEmpty ? "None reported" : allergies.join(", ")}');
    if (chronicConditions.isNotEmpty) {
      buffer.writeln('• Past Health History: ${chronicConditions.join(", ")}');
    }
    buffer.writeln();

    buffer.writeln('🎯 MAIN REASON FOR CONSULTATION');
    buffer.writeln('• $mainConcern');
    buffer.writeln();

    if (symptoms.isNotEmpty) {
      buffer.writeln('🩺 SYMPTOM TIMELINE & SEVERITY');
      for (final s in symptoms) {
        buffer.writeln('• ${s.name} (${s.category})');
        buffer.writeln('  - Started: ${DateFormatter.formatDate(s.startDate)} (${s.duration})');
        buffer.writeln('  - Severity: ${s.severity}/10 | Pattern: ${s.frequency} | Trend: ${s.trend}');
        if (s.trigger.isNotEmpty) buffer.writeln('  - Triggers/Context: ${s.trigger}');
        if (s.notes.isNotEmpty) buffer.writeln('  - Notes: ${s.notes}');
      }
      buffer.writeln();
    }

    if (vitals.isNotEmpty) {
      buffer.writeln('📊 RECENT VITALS (User-Entered)');
      for (final v in vitals) {
        buffer.writeln('• Recorded: ${DateFormatter.formatDateTime(v.recordedAt)}');
        final items = <String>[];
        if (v.hasBP) items.add('BP: ${v.systolicBP}/${v.diastolicBP} mmHg');
        if (v.heartRate != null) items.add('Pulse: ${v.heartRate} bpm');
        if (v.spo2 != null) items.add('SpO2: ${v.spo2}%');
        if (v.temperature != null) items.add('Temp: ${v.temperature}°F');
        if (v.weight != null) items.add('Weight: ${v.weight} kg');
        buffer.writeln('  - ${items.join(" | ")}');
      }
      buffer.writeln();
    }

    if (medications.isNotEmpty) {
      buffer.writeln('💊 CURRENT MEDICATIONS');
      for (final m in medications) {
        buffer.writeln('• ${m.name} - ${m.dosage}');
        buffer.writeln('  - Frequency: ${m.frequency} (${m.timesOfDay.join(", ")})');
        if (m.instructions.isNotEmpty) buffer.writeln('  - Instructions: ${m.instructions}');
      }
      buffer.writeln();
    }

    if (questionsForDoctor.isNotEmpty) {
      buffer.writeln('❓ QUESTIONS FOR DOCTOR');
      for (int i = 0; i < questionsForDoctor.length; i++) {
        buffer.writeln('${i + 1}. ${questionsForDoctor[i]}');
      }
      buffer.writeln();
    }

    if (additionalNotes.isNotEmpty) {
      buffer.writeln('📝 ADDITIONAL PATIENT NOTES');
      buffer.writeln('• $additionalNotes');
      buffer.writeln();
    }

    buffer.writeln('───────────────────────────────────────');
    buffer.writeln('⚠️ DISCLAIMER:');
    buffer.writeln(AppStrings.doctorBriefDisclaimer);
    buffer.writeln('───────────────────────────────────────');

    return buffer.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'patientAge': patientAge,
        'patientGender': patientGender,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'chronicConditions': chronicConditions,
        'mainConcern': mainConcern,
        'symptoms': symptoms.map((s) => s.toJson()).toList(),
        'vitals': vitals.map((v) => v.toJson()).toList(),
        'medications': medications.map((m) => m.toJson()).toList(),
        'questionsForDoctor': questionsForDoctor,
        'additionalNotes': additionalNotes,
        'generatedAt': generatedAt.toIso8601String(),
      };

  factory DoctorBrief.fromJson(Map<String, dynamic> json) => DoctorBrief(
        id: json['id'] as String,
        patientId: json['patientId'] as String? ?? 'user_default',
        patientName: json['patientName'] as String? ?? 'Aarav Sharma',
        patientAge: json['patientAge'] as int? ?? 32,
        patientGender: json['patientGender'] as String? ?? 'Male',
        bloodGroup: json['bloodGroup'] as String? ?? 'O+',
        allergies: List<String>.from(json['allergies'] ?? []),
        chronicConditions: List<String>.from(json['chronicConditions'] ?? []),
        mainConcern: json['mainConcern'] as String? ?? '',
        symptoms: (json['symptoms'] as List? ?? [])
            .map((s) => Symptom.fromJson(Map<String, dynamic>.from(s)))
            .toList(),
        vitals: (json['vitals'] as List? ?? [])
            .map((v) => Vital.fromJson(Map<String, dynamic>.from(v)))
            .toList(),
        medications: (json['medications'] as List? ?? [])
            .map((m) => Medication.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
        questionsForDoctor: List<String>.from(json['questionsForDoctor'] ?? []),
        additionalNotes: json['additionalNotes'] as String? ?? '',
        generatedAt: DateTime.tryParse(json['generatedAt'] ?? '') ?? DateTime.now(),
      );
}
