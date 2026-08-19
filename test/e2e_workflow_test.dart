import 'package:flutter_test/flutter_test.dart';
import 'package:carebridge/data/repositories/health_repository.dart';
import 'package:carebridge/core/utils/text_parser.dart';
import 'package:carebridge/data/models/timeline_event_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CareBridge Competition End-to-End Workflow Tests', () {
    late HealthRepository repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repository = HealthRepository();
      repository.loadDemoData();
    });

    test('1. Verify Demo Patient Data is fully loaded and structured', () {
      expect(repository.activeProfile.name, 'Aarav Sharma');
      expect(repository.activeProfile.age, 32);
      expect(repository.activeProfile.bloodGroup, 'O+');
      expect(repository.activeSymptomsCount, 3);
      expect(repository.scheduledMedsTodayCount, 3);
      expect(repository.vitals.length, 3);
      expect(repository.records.length, 3);
      expect(repository.appointments.length, 2);
      expect(repository.doctorBriefs.length, 1);
    });

    test('2. Verify Timeline aggregates and sorts all health events chronologically', () {
      final timeline = repository.getUnifiedTimeline();
      expect(timeline.isNotEmpty, isTrue);

      // Verify various event types exist
      final hasSymptom = timeline.any((e) => e.type == TimelineEventType.symptom);
      final hasVital = timeline.any((e) => e.type == TimelineEventType.vital);
      final hasMed = timeline.any((e) => e.type == TimelineEventType.medication);
      final hasRecord = timeline.any((e) => e.type == TimelineEventType.record);
      final hasApp = timeline.any((e) => e.type == TimelineEventType.appointment);

      expect(hasSymptom, isTrue);
      expect(hasVital, isTrue);
      expect(hasMed, isTrue);
      expect(hasRecord, isTrue);
      expect(hasApp, isTrue);

      // Verify descending timestamp sort
      for (int i = 0; i < timeline.length - 1; i++) {
        expect(
          timeline[i].timestamp.isAfter(timeline[i + 1].timestamp) ||
              timeline[i].timestamp.isAtSameMomentAs(timeline[i + 1].timestamp),
          isTrue,
        );
      }
    });

    test('3. Test Doctor Brief Compilation from active dataset', () {
      final brief = repository.createDoctorBrief(
        mainConcern: 'Persistent tension headache and neck stiffness',
        selectedSymptoms: repository.symptoms,
        selectedVitals: repository.vitals.take(2).toList(),
        selectedMeds: repository.medications,
        questions: [
          'What could be triggering these headaches?',
          'Is Paracetamol 500mg safe for ongoing use?',
        ],
        additionalNotes: 'Patient sleeps 6 hours per night on average.',
      );

      expect(brief.patientName, 'Aarav Sharma');
      expect(brief.symptoms.length, 3);
      expect(brief.vitals.length, 2);
      expect(brief.medications.length, 3);
      expect(brief.questionsForDoctor.length, 2);

      final shareText = brief.toShareableText();
      expect(shareText, contains('CAREBRIDGE DOCTOR BRIEF'));
      expect(shareText, contains('Aarav Sharma'));
      expect(shareText, contains('Tension Headache'));
      expect(shareText, contains('What could be triggering these headaches?'));
      expect(shareText, contains('It is not a medical diagnosis'));
    });

    test('4. Test Medication Adherence state toggle', () {
      final med = repository.medications.first;
      final time = med.timesOfDay.first;

      repository.updateMedicationStatus(med.id, time, 'taken');
      expect(repository.medications.first.getTodayStatus(time), 'taken');

      repository.updateMedicationStatus(med.id, time, 'upcoming');
      expect(repository.medications.first.getTodayStatus(time), 'upcoming');
    });

    test('5. Test Caregiver Mode Profile Switch to Mom', () {
      repository.loadMomDemoData();
      expect(repository.activeProfile.name, 'Sunita Sharma');
      expect(repository.activeProfile.age, 58);
      expect(repository.activeProfile.relationship, 'Mom');
      expect(repository.activeProfile.bloodGroup, 'B+');
      expect(repository.symptoms.first.name, 'Knee Joint Stiffness');
    });

    test('6. Test Smart Health Organizer Natural Language extraction', () {
      final note = SmartHealthOrganizerParser.parse(
        "I have had sharp stomach pain since yesterday after dinner, severity 6/10, took antacid.",
      );
      expect(note.extractedSymptom, contains('Stomach'));
      expect(note.category, 'Digestive');
      expect(note.severity, 6);
      expect(note.medicationMentioned, contains('Antacid'));
    });
  });
}
