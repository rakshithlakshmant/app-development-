import 'package:flutter_test/flutter_test.dart';
import 'package:carebridge/core/constants/app_strings.dart';
import 'package:carebridge/data/datasources/demo_data_source.dart';
import 'package:carebridge/core/utils/text_parser.dart';

void main() {
  group('CareBridge India Emergency & Safety Compliance Tests', () {
    test('Emergency strings use India national emergency number 112 without 911', () {
      expect(AppStrings.emergencySafetyNotice, contains('112'));
      expect(AppStrings.emergencySafetyNotice, isNot(contains('911')));
      expect(AppStrings.emergencySafetyNotice, contains('National Emergency Helpline — India'));
    });

    test('Standard medical disclaimer is accurate and non-diagnostic', () {
      expect(AppStrings.generalMedicalDisclaimer, contains('CareBridge organizes health information'));
      expect(AppStrings.generalMedicalDisclaimer, contains('It does not diagnose or replace a healthcare professional'));
      expect(AppStrings.doctorBriefDisclaimer, contains('It is not a medical diagnosis'));
    });

    test('Demo profile uses Indian phone number formats and realistic clinical values', () {
      final profile = DemoDataSource.demoAaravProfile;
      expect(profile.emergencyContactPhone, startsWith('+91'));
      expect(profile.name, 'Aarav Sharma');
      expect(profile.allergies, contains('Penicillin (Hives)'));
    });

    test('NLP Parser strictly prevents hallucinating disease diagnoses', () {
      // Test that input with "headache" does NOT invent "Migraine"
      final parsed = SmartHealthOrganizerParser.parse("I have had a headache since Monday evening.");
      expect(parsed.extractedSymptom, 'Headache');
      expect(parsed.category, 'Pain');
      expect(parsed.rawText, isNot(contains('Migraine')));
    });
  });
}
