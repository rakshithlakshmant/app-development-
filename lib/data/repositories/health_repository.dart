import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/user_profile_model.dart';
import '../models/symptom_model.dart';
import '../models/vital_model.dart';
import '../models/medication_model.dart';
import '../models/record_model.dart';
import '../models/appointment_model.dart';
import '../models/doctor_brief_model.dart';
import '../models/timeline_event_model.dart';
import '../datasources/demo_data_source.dart';

class HealthRepository extends ChangeNotifier {
  static const String _profileKey = 'cb_patient_profile';
  static const String _symptomsKey = 'cb_symptoms_list';
  static const String _vitalsKey = 'cb_vitals_list';
  static const String _medsKey = 'cb_medications_list';
  static const String _recordsKey = 'cb_records_list';
  static const String _appointmentsKey = 'cb_appointments_list';
  static const String _briefsKey = 'cb_doctor_briefs_list';
  static const String _initializedKey = 'cb_has_initialized_v1';

  final Uuid _uuid = const Uuid();
  bool _isInitialized = false;

  // Active State
  UserProfile _activeProfile = DemoDataSource.demoAaravProfile;
  List<UserProfile> _allProfiles = [
    DemoDataSource.demoAaravProfile,
    DemoDataSource.demoMomProfile,
  ];
  List<Symptom> _symptoms = [];
  List<Vital> _vitals = [];
  List<Medication> _medications = [];
  List<HealthRecord> _records = [];
  List<Appointment> _appointments = [];
  List<DoctorBrief> _doctorBriefs = [];

  bool get isInitialized => _isInitialized;
  UserProfile get activeProfile => _activeProfile;
  List<UserProfile> get allProfiles => _allProfiles;
  List<Symptom> get symptoms => List.unmodifiable(_symptoms..sort((a, b) => b.startDate.compareTo(a.startDate)));
  List<Vital> get vitals => List.unmodifiable(_vitals..sort((a, b) => b.recordedAt.compareTo(a.recordedAt)));
  List<Medication> get medications => List.unmodifiable(_medications);
  List<HealthRecord> get records => List.unmodifiable(_records..sort((a, b) => b.recordDate.compareTo(a.recordDate)));
  List<Appointment> get appointments => List.unmodifiable(_appointments..sort((a, b) => a.dateTime.compareTo(b.dateTime)));
  List<DoctorBrief> get doctorBriefs => List.unmodifiable(_doctorBriefs..sort((a, b) => b.generatedAt.compareTo(a.generatedAt)));

  // Latest Vital
  Vital? get latestVital => _vitals.isNotEmpty ? _vitals.reduce((a, b) => a.recordedAt.isAfter(b.recordedAt) ? a : b) : null;

  // Upcoming Appointment
  Appointment? get nextUpcomingAppointment {
    final now = DateTime.now();
    final upcoming = _appointments.where((a) => !a.isCompleted && a.dateTime.isAfter(now)).toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return upcoming.first;
  }

  // Dashboard Stats
  int get activeSymptomsCount => _symptoms.length;
  int get scheduledMedsTodayCount => _medications.length;
  int get upcomingAppointmentsCount => _appointments.where((a) => !a.isCompleted && a.dateTime.isAfter(DateTime.now())).length;

  void refresh() {
    notifyListeners();
  }

  HealthRepository() {
    _initRepository();
  }

  Future<void> _initRepository() async {
    final prefs = await SharedPreferences.getInstance();
    final hasInit = prefs.getBool(_initializedKey) ?? false;

    if (!hasInit) {
      // First run: Seed with realistic demo patient data
      loadDemoData();
      await prefs.setBool(_initializedKey, true);
    } else {
      await _loadFromLocal();
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _saveToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, jsonEncode(_activeProfile.toJson()));
      await prefs.setString(_symptomsKey, jsonEncode(_symptoms.map((s) => s.toJson()).toList()));
      await prefs.setString(_vitalsKey, jsonEncode(_vitals.map((v) => v.toJson()).toList()));
      await prefs.setString(_medsKey, jsonEncode(_medications.map((m) => m.toJson()).toList()));
      await prefs.setString(_recordsKey, jsonEncode(_records.map((r) => r.toJson()).toList()));
      await prefs.setString(_appointmentsKey, jsonEncode(_appointments.map((a) => a.toJson()).toList()));
      await prefs.setString(_briefsKey, jsonEncode(_doctorBriefs.map((b) => b.toJson()).toList()));
    } catch (e) {
      debugPrint('Error saving health data: $e');
    }
  }

  Future<void> _loadFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final profileStr = prefs.getString(_profileKey);
      if (profileStr != null) {
        _activeProfile = UserProfile.fromJson(jsonDecode(profileStr));
      }

      final symStr = prefs.getString(_symptomsKey);
      if (symStr != null) {
        final List list = jsonDecode(symStr);
        _symptoms = list.map((item) => Symptom.fromJson(item)).toList();
      }

      final vitStr = prefs.getString(_vitalsKey);
      if (vitStr != null) {
        final List list = jsonDecode(vitStr);
        _vitals = list.map((item) => Vital.fromJson(item)).toList();
      }

      final medStr = prefs.getString(_medsKey);
      if (medStr != null) {
        final List list = jsonDecode(medStr);
        _medications = list.map((item) => Medication.fromJson(item)).toList();
      }

      final recStr = prefs.getString(_recordsKey);
      if (recStr != null) {
        final List list = jsonDecode(recStr);
        _records = list.map((item) => HealthRecord.fromJson(item)).toList();
      }

      final appStr = prefs.getString(_appointmentsKey);
      if (appStr != null) {
        final List list = jsonDecode(appStr);
        _appointments = list.map((item) => Appointment.fromJson(item)).toList();
      }

      final brfStr = prefs.getString(_briefsKey);
      if (brfStr != null) {
        final List list = jsonDecode(brfStr);
        _doctorBriefs = list.map((item) => DoctorBrief.fromJson(item)).toList();
      }
    } catch (e) {
      debugPrint('Error loading health data: $e');
    }
  }

  // ----------------------------------------------------
  // PROFILE & CAREGIVER MANAGEMENT
  // ----------------------------------------------------
  void switchProfile(UserProfile profile) {
    _activeProfile = profile;
    notifyListeners();
    _saveToLocal();
  }

  void updateProfile(UserProfile updated) {
    _activeProfile = updated;
    final index = _allProfiles.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _allProfiles[index] = updated;
    } else {
      _allProfiles.add(updated);
    }
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // SYMPTOMS CRUD
  // ----------------------------------------------------
  void addSymptom({
    required String name,
    required String category,
    required DateTime startDate,
    required String duration,
    required int severity,
    required String frequency,
    required String trend,
    required String trigger,
    required String notes,
  }) {
    final newSymptom = Symptom(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      name: name,
      category: category,
      startDate: startDate,
      duration: duration,
      severity: severity,
      frequency: frequency,
      trend: trend,
      trigger: trigger,
      notes: notes,
      loggedAt: DateTime.now(),
    );
    _symptoms.insert(0, newSymptom);
    notifyListeners();
    _saveToLocal();
  }

  void updateSymptom(Symptom updated) {
    final index = _symptoms.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _symptoms[index] = updated;
      notifyListeners();
      _saveToLocal();
    }
  }

  void deleteSymptom(String id) {
    _symptoms.removeWhere((s) => s.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // VITALS CRUD
  // ----------------------------------------------------
  void addVital({
    int? systolicBP,
    int? diastolicBP,
    int? heartRate,
    double? spo2,
    double? temperature,
    double? weight,
    String notes = '',
    DateTime? recordedAt,
  }) {
    final newVital = Vital(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      systolicBP: systolicBP,
      diastolicBP: diastolicBP,
      heartRate: heartRate,
      spo2: spo2,
      temperature: temperature,
      weight: weight,
      notes: notes,
      recordedAt: recordedAt ?? DateTime.now(),
    );
    _vitals.insert(0, newVital);
    notifyListeners();
    _saveToLocal();
  }

  void deleteVital(String id) {
    _vitals.removeWhere((v) => v.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // MEDICATIONS CRUD & ADHERENCE
  // ----------------------------------------------------
  void addMedication({
    required String name,
    required String dosage,
    required String frequency,
    required List<String> timesOfDay,
    required DateTime startDate,
    DateTime? endDate,
    String instructions = '',
  }) {
    final newMed = Medication(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      name: name,
      dosage: dosage,
      frequency: frequency,
      timesOfDay: timesOfDay,
      startDate: startDate,
      endDate: endDate,
      instructions: instructions,
    );
    _medications.add(newMed);
    notifyListeners();
    _saveToLocal();
  }

  void updateMedicationStatus(String medId, String timeSlot, String status) {
    final index = _medications.indexWhere((m) => m.id == medId);
    if (index != -1) {
      _medications[index] = _medications[index].withStatusUpdated(timeSlot, status);
      notifyListeners();
      _saveToLocal();
    }
  }

  void deleteMedication(String id) {
    _medications.removeWhere((m) => m.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // HEALTH RECORDS CRUD
  // ----------------------------------------------------
  void addRecord({
    required String title,
    required String category,
    required DateTime recordDate,
    required String providerName,
    required String summaryNotes,
    String fileType = 'PDF',
    String simulatedFileSize = '1.0 MB',
  }) {
    final newRecord = HealthRecord(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      title: title,
      category: category,
      recordDate: recordDate,
      providerName: providerName,
      summaryNotes: summaryNotes,
      fileType: fileType,
      simulatedFileSize: simulatedFileSize,
    );
    _records.insert(0, newRecord);
    notifyListeners();
    _saveToLocal();
  }

  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // APPOINTMENTS CRUD
  // ----------------------------------------------------
  void addAppointment({
    required String doctorName,
    required String specialty,
    required DateTime dateTime,
    required String location,
    String notes = '',
  }) {
    final newApp = Appointment(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      doctorName: doctorName,
      specialty: specialty,
      dateTime: dateTime,
      location: location,
      notes: notes,
    );
    _appointments.add(newApp);
    notifyListeners();
    _saveToLocal();
  }

  void toggleAppointmentComplete(String id) {
    final index = _appointments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _appointments[index];
      _appointments[index] = current.copyWith(isCompleted: !current.isCompleted);
      notifyListeners();
      _saveToLocal();
    }
  }

  void deleteAppointment(String id) {
    _appointments.removeWhere((a) => a.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // DOCTOR BRIEFS
  // ----------------------------------------------------
  DoctorBrief createDoctorBrief({
    required String mainConcern,
    required List<Symptom> selectedSymptoms,
    required List<Vital> selectedVitals,
    required List<Medication> selectedMeds,
    required List<String> questions,
    String additionalNotes = '',
  }) {
    final brief = DoctorBrief(
      id: _uuid.v4(),
      patientId: _activeProfile.id,
      patientName: _activeProfile.name,
      patientAge: _activeProfile.age,
      patientGender: _activeProfile.gender,
      bloodGroup: _activeProfile.bloodGroup,
      allergies: _activeProfile.allergies,
      chronicConditions: _activeProfile.chronicConditions,
      mainConcern: mainConcern,
      symptoms: selectedSymptoms,
      vitals: selectedVitals,
      medications: selectedMeds,
      questionsForDoctor: questions,
      additionalNotes: additionalNotes,
      generatedAt: DateTime.now(),
    );
    _doctorBriefs.insert(0, brief);
    notifyListeners();
    _saveToLocal();
    return brief;
  }

  void deleteDoctorBrief(String id) {
    _doctorBriefs.removeWhere((b) => b.id == id);
    notifyListeners();
    _saveToLocal();
  }

  // ----------------------------------------------------
  // TIMELINE AGGREGATION
  // ----------------------------------------------------
  List<TimelineEvent> getUnifiedTimeline() {
    final List<TimelineEvent> events = [];

    for (final s in _symptoms) {
      events.add(TimelineEvent(
        id: 'ev_sym_${s.id}',
        type: TimelineEventType.symptom,
        title: '${s.name} (${s.severity}/10)',
        description: 'Category: ${s.category} • Pattern: ${s.frequency} • Trend: ${s.trend}',
        timestamp: s.startDate,
        referenceId: s.id,
        severity: s.severity,
      ));
    }

    for (final v in _vitals) {
      final items = <String>[];
      if (v.hasBP) items.add('BP: ${v.systolicBP}/${v.diastolicBP} mmHg');
      if (v.heartRate != null) items.add('HR: ${v.heartRate} bpm');
      if (v.spo2 != null) items.add('SpO2: ${v.spo2}%');
      events.add(TimelineEvent(
        id: 'ev_vit_${v.id}',
        type: TimelineEventType.vital,
        title: 'Vitals Recorded',
        description: items.isNotEmpty ? items.join(' | ') : 'Health check recorded',
        timestamp: v.recordedAt,
        referenceId: v.id,
      ));
    }

    for (final m in _medications) {
      events.add(TimelineEvent(
        id: 'ev_med_${m.id}',
        type: TimelineEventType.medication,
        title: '${m.name} (${m.dosage})',
        description: 'Frequency: ${m.frequency} • ${m.instructions}',
        timestamp: m.startDate,
        referenceId: m.id,
      ));
    }

    for (final r in _records) {
      events.add(TimelineEvent(
        id: 'ev_rec_${r.id}',
        type: TimelineEventType.record,
        title: r.title,
        description: '${r.category} from ${r.providerName}',
        timestamp: r.recordDate,
        referenceId: r.id,
      ));
    }

    for (final a in _appointments) {
      events.add(TimelineEvent(
        id: 'ev_app_${a.id}',
        type: TimelineEventType.appointment,
        title: 'Consultation: ${a.doctorName}',
        description: '${a.specialty} at ${a.location}',
        timestamp: a.dateTime,
        referenceId: a.id,
      ));
    }

    for (final b in _doctorBriefs) {
      events.add(TimelineEvent(
        id: 'ev_brf_${b.id}',
        type: TimelineEventType.doctorBrief,
        title: 'Doctor Brief Generated',
        description: 'Concern: ${b.mainConcern}',
        timestamp: b.generatedAt,
        referenceId: b.id,
      ));
    }

    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events;
  }

  // ----------------------------------------------------
  // GLOBAL SEARCH
  // ----------------------------------------------------
  List<TimelineEvent> searchHealthData(String query) {
    if (query.trim().isEmpty) return getUnifiedTimeline();
    final q = query.toLowerCase();
    return getUnifiedTimeline().where((ev) {
      return ev.title.toLowerCase().contains(q) || ev.description.toLowerCase().contains(q);
    }).toList();
  }

  // ----------------------------------------------------
  // DEMO & RESET HELPERS (Competition 60s pitch)
  // ----------------------------------------------------
  void loadDemoData() {
    _activeProfile = DemoDataSource.demoAaravProfile;
    _allProfiles = [
      DemoDataSource.demoAaravProfile,
      DemoDataSource.demoMomProfile,
    ];
    _symptoms = DemoDataSource.demoSymptoms;
    _vitals = DemoDataSource.demoVitals;
    _medications = DemoDataSource.demoMedications;
    _records = DemoDataSource.demoRecords;
    _appointments = DemoDataSource.demoAppointments;
    _doctorBriefs = [DemoDataSource.demoDoctorBrief];
    notifyListeners();
    _saveToLocal();
  }

  void loadMomDemoData() {
    _activeProfile = DemoDataSource.demoMomProfile;
    _symptoms = [
      Symptom(
        id: 'sym_mom_1',
        patientId: 'patient_mom',
        name: 'Knee Joint Stiffness',
        category: 'Pain',
        startDate: DateTime.now().subtract(const Duration(days: 6)),
        duration: '6 days',
        severity: 5,
        frequency: 'Intermittent',
        trend: 'Stable',
        trigger: 'Climbing stairs in morning',
        notes: 'Mild discomfort in right knee, improving after light walk.',
        loggedAt: DateTime.now().subtract(const Duration(days: 6)),
      ),
    ];
    _vitals = [
      Vital(
        id: 'vit_mom_1',
        patientId: 'patient_mom',
        systolicBP: 130,
        diastolicBP: 84,
        heartRate: 74,
        spo2: 98.0,
        temperature: 98.6,
        weight: 64.0,
        notes: 'Routine blood pressure checkup at home.',
        recordedAt: DateTime.now().subtract(const Duration(hours: 4)),
      ),
    ];
    _medications = [
      Medication(
        id: 'med_mom_1',
        patientId: 'patient_mom',
        name: 'Amlodipine 5mg',
        dosage: '5 mg (1 Tab)',
        frequency: 'Once daily',
        timesOfDay: ['08:00 AM'],
        startDate: DateTime.now().subtract(const Duration(days: 120)),
        instructions: 'Take in the morning post-breakfast for blood pressure.',
        logs: {
          '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}_08:00 AM': 'taken',
        },
      ),
    ];
    _records = [
      HealthRecord(
        id: 'rec_mom_1',
        patientId: 'patient_mom',
        title: 'Lipid Profile & HbA1c Report',
        category: 'Lab Report',
        recordDate: DateTime.now().subtract(const Duration(days: 45)),
        providerName: 'Metropolis Healthcare',
        summaryNotes: 'HbA1c: 5.6% (Normal), Total Cholesterol: 188 mg/dL.',
        fileType: 'PDF',
      ),
    ];
    _appointments = [
      Appointment(
        id: 'app_mom_1',
        patientId: 'patient_mom',
        doctorName: 'Dr. Kulkarni (Cardiology)',
        specialty: 'Cardiologist',
        dateTime: DateTime.now().add(const Duration(days: 5, hours: 3)),
        location: 'Heart Care Institute, OPD 2',
        notes: 'Routine 6-month BP management evaluation.',
      ),
    ];
    _doctorBriefs = [];
    notifyListeners();
    _saveToLocal();
  }

  void clearAllData() {
    _activeProfile = UserProfile(
      id: 'patient_custom',
      name: 'New Patient',
      age: 28,
      gender: 'Other',
      bloodGroup: 'Not specified',
      allergies: [],
      emergencyContactName: '',
      emergencyContactPhone: '',
      emergencyContactRelation: '',
      chronicConditions: [],
    );
    _symptoms.clear();
    _vitals.clear();
    _medications.clear();
    _records.clear();
    _appointments.clear();
    _doctorBriefs.clear();
    notifyListeners();
    _saveToLocal();
  }
}
