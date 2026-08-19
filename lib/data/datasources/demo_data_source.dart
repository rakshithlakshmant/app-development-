import '../models/user_profile_model.dart';
import '../models/symptom_model.dart';
import '../models/vital_model.dart';
import '../models/medication_model.dart';
import '../models/record_model.dart';
import '../models/appointment_model.dart';
import '../models/doctor_brief_model.dart';

class DemoDataSource {
  // Primary Demo Patient: Aarav Sharma (32 y/o)
  static UserProfile get demoAaravProfile => UserProfile(
        id: 'patient_aarav',
        name: 'Aarav Sharma',
        age: 32,
        gender: 'Male',
        bloodGroup: 'O+',
        allergies: ['Penicillin (Hives)', 'Dust Mites'],
        emergencyContactName: 'Priya Sharma',
        emergencyContactPhone: '+91 98765 43210',
        emergencyContactRelation: 'Spouse',
        chronicConditions: ['Mild Seasonal Rhinitis'],
        relationship: 'Self',
      );

  // Mom Demo Profile: Sunita Sharma (58 y/o)
  static UserProfile get demoMomProfile => UserProfile(
        id: 'patient_mom',
        name: 'Sunita Sharma',
        age: 58,
        gender: 'Female',
        bloodGroup: 'B+',
        allergies: ['Sulfa drugs'],
        emergencyContactName: 'Aarav Sharma',
        emergencyContactPhone: '+91 98765 11223',
        emergencyContactRelation: 'Son',
        chronicConditions: ['Hypertension (Managed)', 'Mild Osteoarthritis'],
        relationship: 'Mom',
      );

  // Fictional Demo Symptoms
  static List<Symptom> get demoSymptoms {
    final now = DateTime.now();
    return [
      Symptom(
        id: 'sym_1',
        patientId: 'patient_aarav',
        name: 'Tension Headache',
        category: 'Pain',
        startDate: now.subtract(const Duration(days: 4)),
        duration: '4 days',
        severity: 6,
        frequency: 'Intermittent',
        trend: 'Worsening',
        trigger: 'Prolonged laptop screen use and late night deadlines',
        notes: 'Dull band-like ache across forehead and temples. Exacerbated by evening screen fatigue.',
        loggedAt: now.subtract(const Duration(days: 4)),
      ),
      Symptom(
        id: 'sym_2',
        patientId: 'patient_aarav',
        name: 'Neck & Shoulder Stiffness',
        category: 'Pain',
        startDate: now.subtract(const Duration(days: 3)),
        duration: '3 days',
        severity: 4,
        frequency: 'Constant',
        trend: 'Stable',
        trigger: 'Continuous desk posture',
        notes: 'Trapezius muscle tightness. Mild relief with warm compress.',
        loggedAt: now.subtract(const Duration(days: 3)),
      ),
      Symptom(
        id: 'sym_3',
        patientId: 'patient_aarav',
        name: 'Afternoon Fatigue',
        category: 'General',
        startDate: now.subtract(const Duration(days: 2)),
        duration: '2 days',
        severity: 3,
        frequency: 'Occasional',
        trend: 'Improving',
        trigger: 'Irregular sleep cycle',
        notes: 'Feeling sluggish post-lunch around 3 PM.',
        loggedAt: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  // Fictional Demo Vitals (User-Entered)
  static List<Vital> get demoVitals {
    final now = DateTime.now();
    return [
      Vital(
        id: 'vit_1',
        patientId: 'patient_aarav',
        systolicBP: 122,
        diastolicBP: 80,
        heartRate: 72,
        spo2: 99.0,
        temperature: 98.4,
        weight: 68.5,
        notes: 'Morning resting vitals recorded at home.',
        recordedAt: now.subtract(const Duration(hours: 3)),
      ),
      Vital(
        id: 'vit_2',
        patientId: 'patient_aarav',
        systolicBP: 126,
        diastolicBP: 82,
        heartRate: 78,
        spo2: 98.0,
        temperature: 98.6,
        weight: 68.7,
        notes: 'Evening reading after office work.',
        recordedAt: now.subtract(const Duration(days: 2, hours: 4)),
      ),
      Vital(
        id: 'vit_3',
        patientId: 'patient_aarav',
        systolicBP: 120,
        diastolicBP: 78,
        heartRate: 70,
        spo2: 99.0,
        temperature: 98.2,
        weight: 68.6,
        notes: 'Baseline check.',
        recordedAt: now.subtract(const Duration(days: 5, hours: 2)),
      ),
    ];
  }

  // Fictional Demo Medications
  static List<Medication> get demoMedications {
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return [
      Medication(
        id: 'med_1',
        patientId: 'patient_aarav',
        name: 'Paracetamol',
        dosage: '500 mg (1 Tablet)',
        frequency: 'As needed (SOS)',
        timesOfDay: ['02:00 PM'],
        startDate: now.subtract(const Duration(days: 4)),
        instructions: 'Take after meal only if headache exceeds moderate severity.',
        logs: {'${todayStr}_02:00 PM': 'taken'},
      ),
      Medication(
        id: 'med_2',
        patientId: 'patient_aarav',
        name: 'Multivitamin Complex',
        dosage: '1 Capsule',
        frequency: 'Once daily',
        timesOfDay: ['09:00 AM'],
        startDate: now.subtract(const Duration(days: 30)),
        instructions: 'Take post-breakfast with a glass of water.',
        logs: {'${todayStr}_09:00 AM': 'taken'},
      ),
      Medication(
        id: 'med_3',
        patientId: 'patient_aarav',
        name: 'Lubricating Eye Drops',
        dosage: '1-2 Drops',
        frequency: 'Twice daily',
        timesOfDay: ['10:00 AM', '09:00 PM'],
        startDate: now.subtract(const Duration(days: 14)),
        instructions: 'Instill in both eyes for digital eye strain.',
        logs: {
          '${todayStr}_10:00 AM': 'taken',
          '${todayStr}_09:00 PM': 'upcoming',
        },
      ),
    ];
  }

  // Fictional Demo Health Documents & Records
  static List<HealthRecord> get demoRecords {
    final now = DateTime.now();
    return [
      HealthRecord(
        id: 'rec_1',
        patientId: 'patient_aarav',
        title: 'Routine CBC & Metabolic Profile',
        category: 'Lab Report',
        recordDate: now.subtract(const Duration(days: 28)),
        providerName: 'Apex Diagnostic Centre',
        summaryNotes: 'Hemoglobin: 15.2 g/dL, Fasting Glucose: 92 mg/dL, Normal kidney & liver function.',
        fileType: 'PDF',
        simulatedFileSize: '1.4 MB',
      ),
      HealthRecord(
        id: 'rec_2',
        patientId: 'patient_aarav',
        title: 'Annual Health Checkup Note',
        category: 'Doctor Note',
        recordDate: now.subtract(const Duration(days: 90)),
        providerName: 'Dr. Mehta, Family Medicine',
        summaryNotes: 'Cardiovascular assessment clear. Advised regular ergonomic breaks & hydration.',
        fileType: 'PDF',
        simulatedFileSize: '850 KB',
      ),
      HealthRecord(
        id: 'rec_3',
        patientId: 'patient_aarav',
        title: 'Covid-19 Booster Vaccination Certificate',
        category: 'Vaccination Record',
        recordDate: now.subtract(const Duration(days: 320)),
        providerName: 'City Health Immunization Unit',
        summaryNotes: 'Precautionary booster dose administered without adverse reaction.',
        fileType: 'PDF',
        simulatedFileSize: '420 KB',
      ),
    ];
  }

  // Fictional Demo Appointments
  static List<Appointment> get demoAppointments {
    final now = DateTime.now();
    return [
      Appointment(
        id: 'app_1',
        patientId: 'patient_aarav',
        doctorName: 'Dr. Ananya Sharma, MD',
        specialty: 'Neurologist & Headache Specialist',
        dateTime: now.add(const Duration(days: 1, hours: 2)), // Tomorrow
        location: 'City Care Specialty Hospital, Suite 402',
        notes: 'Review tension headache pattern, discuss ergonomic modifications and preventive care.',
        isCompleted: false,
      ),
      Appointment(
        id: 'app_2',
        patientId: 'patient_aarav',
        doctorName: 'Dr. Rajesh Gupta',
        specialty: 'Dentist (Oral Health)',
        dateTime: now.subtract(const Duration(days: 45)),
        location: 'Gupta Dental Care Clinic',
        notes: 'Biannual dental checkup and routine cleaning.',
        isCompleted: true,
      ),
    ];
  }

  // Pre-generated Demo Doctor Brief (Instantly viewable)
  static DoctorBrief get demoDoctorBrief {
    final now = DateTime.now();
    return DoctorBrief(
      id: 'brief_demo_aarav',
      patientId: 'patient_aarav',
      patientName: 'Aarav Sharma',
      patientAge: 32,
      patientGender: 'Male',
      bloodGroup: 'O+',
      allergies: ['Penicillin (Hives)', 'Dust Mites'],
      chronicConditions: ['Mild Seasonal Rhinitis'],
      mainConcern: 'Persistent tension headaches for 4 days with neck tightness, worsening toward late evenings during screen work.',
      symptoms: demoSymptoms,
      vitals: demoVitals.take(2).toList(),
      medications: demoMedications,
      questionsForDoctor: [
        'Could prolonged screen work and desk ergonomics be the primary trigger for these headaches?',
        'Are there specific neck/shoulder physiotherapy exercises you recommend?',
        'Is occasional Paracetamol 500mg appropriate, or should I avoid frequent use?',
        'What red flags should I watch for regarding headache severity?',
      ],
      additionalNotes: 'Patient notes: Drinking ~2.5L water daily, sleep slightly disrupted over past 3 nights.',
      generatedAt: now.subtract(const Duration(minutes: 15)),
    );
  }
}
