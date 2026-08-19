import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';
import '../widgets/questions_selector.dart';
import 'brief_preview_screen.dart';

class BriefWizardScreen extends StatefulWidget {
  final HealthRepository repository;

  const BriefWizardScreen({super.key, required this.repository});

  @override
  State<BriefWizardScreen> createState() => _BriefWizardScreenState();
}

class _BriefWizardScreenState extends State<BriefWizardScreen> {
  int _currentStep = 0;
  final TextEditingController _concernController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final Set<String> _selectedSymptomIds = {};
  final Set<String> _selectedVitalIds = {};
  final Set<String> _selectedMedIds = {};
  List<String> _selectedQuestions = [
    'What is the most likely cause of these symptoms?',
    'Are there side effects or drug interactions with my current medicines?',
    'What warning signs should prompt urgent medical attention?',
  ];

  @override
  void initState() {
    super.initState();
    // Default select all available symptoms, recent vitals, and active meds
    _selectedSymptomIds.addAll(widget.repository.symptoms.map((s) => s.id));
    _selectedVitalIds.addAll(widget.repository.vitals.take(2).map((v) => v.id));
    _selectedMedIds.addAll(widget.repository.medications.map((m) => m.id));

    // Pre-fill concern from primary symptom if available
    if (widget.repository.symptoms.isNotEmpty) {
      final first = widget.repository.symptoms.first;
      _concernController.text = '${first.name} for ${first.duration}, ${first.notes}';
    } else {
      _concernController.text = 'Follow-up consultation regarding general health and symptom review.';
    }
  }

  @override
  void dispose() {
    _concernController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _generateAndNavigate() async {
    final selectedSymptoms = widget.repository.symptoms
        .where((s) => _selectedSymptomIds.contains(s.id))
        .toList();
    final selectedVitals = widget.repository.vitals
        .where((v) => _selectedVitalIds.contains(v.id))
        .toList();
    final selectedMeds = widget.repository.medications
        .where((m) => _selectedMedIds.contains(m.id))
        .toList();

    // Show quick compilation feedback
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Compiling Doctor Brief...',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 6),
              Text(
                'Synthesizing ${selectedSymptoms.length} symptoms, ${selectedVitals.length} vitals, and ${selectedMeds.length} medications.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 600));

    final brief = widget.repository.createDoctorBrief(
      mainConcern: _concernController.text.trim().isNotEmpty
          ? _concernController.text.trim()
          : 'Consultation & Health Review',
      selectedSymptoms: selectedSymptoms,
      selectedVitals: selectedVitals,
      selectedMeds: selectedMeds,
      questions: _selectedQuestions,
      additionalNotes: _notesController.text.trim(),
    );

    if (mounted) {
      Navigator.of(context).pop(); // Close compilation dialog
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BriefPreviewScreen(
            brief: brief,
            repository: widget.repository,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final patient = widget.repository.activeProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Doctor Brief'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 5) {
            setState(() => _currentStep += 1);
          } else {
            _generateAndNavigate();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          } else {
            Navigator.of(context).pop();
          }
        },
        controlsBuilder: (context, details) {
          final isLastStep = _currentStep == 5;
          return Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: details.onStepContinue,
                    icon: Icon(
                      isLastStep ? Icons.assignment_turned_in_rounded : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(isLastStep ? 'Generate Doctor Brief' : 'Next Step'),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          // STEP 1: Main Concern
          Step(
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            title: const Text('Step 1: Main Concern'),
            subtitle: const Text('Primary reason for this doctor consultation'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.secondary.withAlpha(50)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline, size: 20, color: AppColors.secondary),
                      const SizedBox(width: 8),
                      Text(
                        'Patient: ${patient.name} (${patient.age}y, ${patient.bloodGroup})',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _concernController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'What is your primary concern today?',
                    hintText: 'e.g. Throbbing tension headaches for 4 days, worse in evening.',
                  ),
                ),
              ],
            ),
          ),

          // STEP 2: Symptoms
          Step(
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            title: const Text('Step 2: Review Symptoms'),
            subtitle: Text('${_selectedSymptomIds.length} symptoms selected'),
            content: widget.repository.symptoms.isEmpty
                ? const Text('No symptoms logged yet. You can still proceed.')
                : Column(
                    children: widget.repository.symptoms.map((s) {
                      final isSelected = _selectedSymptomIds.contains(s.id);
                      final sevColor = AppColors.getSeverityColor(s.severity);
                      return CheckboxListTile(
                        value: isSelected,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedSymptomIds.add(s.id);
                            } else {
                              _selectedSymptomIds.remove(s.id);
                            }
                          });
                        },
                        title: Text(
                          s.name,
                          style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400),
                        ),
                        subtitle: Text(
                          'Severity: ${s.severity}/10 (${s.trend}) • Started ${s.duration} ago',
                          style: TextStyle(fontSize: 12, color: isSelected ? sevColor : null),
                        ),
                        secondary: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: sevColor.withAlpha(40),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${s.severity}/10',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: sevColor),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),

          // STEP 3: Vitals
          Step(
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            title: const Text('Step 3: Review Recent Vitals'),
            subtitle: Text('${_selectedVitalIds.length} readings selected'),
            content: widget.repository.vitals.isEmpty
                ? const Text('No vitals recorded yet. You can still proceed.')
                : Column(
                    children: widget.repository.vitals.map((v) {
                      final isSelected = _selectedVitalIds.contains(v.id);
                      final items = <String>[];
                      if (v.hasBP) items.add('BP: ${v.systolicBP}/${v.diastolicBP} mmHg');
                      if (v.heartRate != null) items.add('Pulse: ${v.heartRate} bpm');
                      if (v.spo2 != null) items.add('SpO2: ${v.spo2}%');

                      return CheckboxListTile(
                        value: isSelected,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedVitalIds.add(v.id);
                            } else {
                              _selectedVitalIds.remove(v.id);
                            }
                          });
                        },
                        title: Text(
                          DateFormatter.formatDateTime(v.recordedAt),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          items.join(' | '),
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                  ),
          ),

          // STEP 4: Medications & Allergies
          Step(
            isActive: _currentStep >= 3,
            state: _currentStep > 3 ? StepState.complete : StepState.indexed,
            title: const Text('Step 4: Medications & Allergies'),
            subtitle: Text('${_selectedMedIds.length} medicines included'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (patient.allergies.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF451A1A) : AppColors.dangerContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.danger),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Allergies: ${patient.allergies.join(", ")}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (widget.repository.medications.isEmpty)
                  const Text('No current medications recorded.')
                else
                  ...widget.repository.medications.map((m) {
                    final isSelected = _selectedMedIds.contains(m.id);
                    return CheckboxListTile(
                      value: isSelected,
                      activeColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedMedIds.add(m.id);
                          } else {
                            _selectedMedIds.remove(m.id);
                          }
                        });
                      },
                      title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      subtitle: Text('${m.dosage} • ${m.frequency}', style: const TextStyle(fontSize: 12)),
                    );
                  }),
              ],
            ),
          ),

          // STEP 5: Questions for Doctor
          Step(
            isActive: _currentStep >= 4,
            state: _currentStep > 4 ? StepState.complete : StepState.indexed,
            title: const Text('Step 5: Questions for Doctor'),
            subtitle: Text('${_selectedQuestions.length} questions prepared'),
            content: QuestionsSelectorWidget(
              selectedQuestions: _selectedQuestions,
              onChanged: (newList) => setState(() => _selectedQuestions = newList),
            ),
          ),

          // STEP 6: Final Review
          Step(
            isActive: _currentStep >= 5,
            title: const Text('Step 6: Additional Notes & Generate'),
            subtitle: const Text('Add extra context before compiling'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes for Doctor (Optional)',
                    hintText: 'e.g. Drinking 2.5L water daily, sleep slightly disturbed.',
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accent.withAlpha(80)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_outlined, size: 20, color: AppColors.accent),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Ready to compile your structured Doctor Brief. Tap below to preview and share.',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
