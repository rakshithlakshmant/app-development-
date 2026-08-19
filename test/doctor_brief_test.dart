import 'package:flutter_test/flutter_test.dart';
import 'package:carebridge/core/utils/text_parser.dart';
import 'package:carebridge/data/datasources/demo_data_source.dart';

void main() {
  group('CareBridge Medical & Brief Model Tests', () {
    test('Aarav demo dataset is populated and clinically structured', () {
      final profile = DemoDataSource.demoAaravProfile;
      expect(profile.name, 'Aarav Sharma');
      expect(profile.bloodGroup, 'O+');
      expect(profile.allergies, contains('Penicillin (Hives)'));

      final symptoms = DemoDataSource.demoSymptoms;
      expect(symptoms.length, 3);
      expect(symptoms.first.name, 'Tension Headache');
      expect(symptoms.first.severity, 6);

      final vitals = DemoDataSource.demoVitals;
      expect(vitals.first.hasBP, isTrue);
      expect(vitals.first.systolicBP, 122);
      expect(vitals.first.diastolicBP, 80);

      final meds = DemoDataSource.demoMedications;
      expect(meds.length, 3);
      expect(meds.first.name, 'Paracetamol');
    });

    test('Doctor Brief compiler generates formatted consultation summary with safety disclaimer', () {
      final brief = DemoDataSource.demoDoctorBrief;
      final text = brief.toShareableText();

      expect(text, contains('CAREBRIDGE DOCTOR BRIEF'));
      expect(text, contains('Aarav Sharma'));
      expect(text, contains('Tension Headache'));
      expect(text, contains('122/80 mmHg'));
      expect(text, contains('Paracetamol'));
      expect(text, contains('DISCLAIMER'));
      expect(text, contains('It is not a medical diagnosis'));
    });

    test('Smart Health Organizer NLP engine correctly extracts structured fields offline', () {
      const raw = "I've had a severe headache since Monday evening that gets worse with bright laptop screens. I took paracetamol 500mg.";
      final parsed = SmartHealthOrganizerParser.parse(raw);

      expect(parsed.extractedSymptom, 'Headache');
      expect(parsed.category, 'Pain');
      expect(parsed.severity, greaterThanOrEqualTo(6));
      expect(parsed.onsetOrDuration, contains('Monday'));
      expect(parsed.medicationMentioned, isNotNull);
      expect(parsed.suggestedQuestions.isNotEmpty, isTrue);
    });
  });
}
