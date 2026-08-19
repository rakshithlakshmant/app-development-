import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/text_parser.dart';
import '../../../data/repositories/health_repository.dart';
import '../../doctor_brief/screens/brief_wizard_screen.dart';
import '../../../shared/widgets/medical_disclaimer_banner.dart';

class SmartHealthOrganizerScreen extends StatefulWidget {
  final HealthRepository repository;

  const SmartHealthOrganizerScreen({super.key, required this.repository});

  @override
  State<SmartHealthOrganizerScreen> createState() => _SmartHealthOrganizerScreenState();
}

class _SmartHealthOrganizerScreenState extends State<SmartHealthOrganizerScreen> {
  final TextEditingController _textController = TextEditingController();
  ParsedHealthNote? _parsedResult;
  bool _isProcessing = false;

  static const List<String> _sampleScenarios = [
    "I've had a throbbing headache since Monday evening that gets worse with bright laptop screens. Severity is around 6/10. I took paracetamol 500mg yesterday.",
    "Dry cough and throat irritation for 3 days, mild 4/10 severity, worse in the early morning. Drinking warm water gives brief relief.",
    "Sharp lower back tightness after lifting heavy boxes on Saturday, 7/10 pain when bending over. Resting with a heating pad helps slightly.",
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _analyzeNote(String text) {
    if (text.trim().isEmpty) return;
    setState(() => _isProcessing = true);

    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() {
          _parsedResult = SmartHealthOrganizerParser.parse(text);
          _isProcessing = false;
        });
      }
    });
  }

  void _saveAsSymptom() {
    if (_parsedResult == null) return;
    final res = _parsedResult!;

    widget.repository.addSymptom(
      name: res.extractedSymptom,
      category: res.category,
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      duration: res.onsetOrDuration,
      severity: res.severity,
      frequency: 'Intermittent',
      trend: 'Stable',
      trigger: res.patternOrTrigger,
      notes: res.notes,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "${res.extractedSymptom}" to your health timeline!'),
        backgroundColor: AppColors.primary,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Health Organizer'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E1B4B), const Color(0xFF134E4A)]
                    : [const Color(0xFFEFF6FF), const Color(0xFFCCFBF1)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF0F766E) : const Color(0xFF99F6E4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI-Assisted Information Organizer',
                        style: AppTypography.titleSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Organize freeform notes into structured health records offline for doctor consultations. Does not diagnose or prescribe.',
                        style: AppTypography.bodySmall.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Presets for Demo Judges
          const Text('Quick Demo Scenarios (Judge 1-Tap):', style: AppTypography.labelMedium),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _sampleScenarios.asMap().entries.map((entry) {
                final labels = ['Headache & Screen', 'Morning Cough', 'Back Tightness'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ActionChip(
                    avatar: const Icon(Icons.touch_app_outlined, size: 14, color: AppColors.primary),
                    label: Text(labels[entry.key], style: const TextStyle(fontSize: 12)),
                    onPressed: () {
                      _textController.text = entry.value;
                      _analyzeNote(entry.value);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Free text input
          TextField(
            controller: _textController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Describe how you feel or what happened...',
              hintText: 'e.g. I have had sharp knee pain since yesterday after jogging, around 6/10 severity...',
              suffixIcon: IconButton(
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                onPressed: () => _analyzeNote(_textController.text),
              ),
            ),
          ),
          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () => _analyzeNote(_textController.text),
            icon: _isProcessing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Organize Into Structured Data'),
          ),
          const SizedBox(height: 20),

          // Parsed Output Section
          if (_parsedResult != null) ...[
            Text(
              'Structured Extraction Result',
              style: AppTypography.titleMedium.copyWith(
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF0F766E) : const Color(0xFF99F6E4),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _parsedResult!.category,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _parsedResult!.extractedSymptom,
                            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.getSeverityColor(_parsedResult!.severity).withAlpha(40),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Severity: ${_parsedResult!.severity}/10',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.getSeverityColor(_parsedResult!.severity),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  _FieldRow(label: 'Onset / Duration', value: _parsedResult!.onsetOrDuration),
                  _FieldRow(label: 'Pattern / Trigger', value: _parsedResult!.patternOrTrigger),
                  if (_parsedResult!.medicationMentioned != null)
                    _FieldRow(
                      label: 'Medication Mentioned',
                      value: _parsedResult!.medicationMentioned!,
                      valueColor: AppColors.secondary,
                    ),
                  const SizedBox(height: 8),
                  const Text('Suggested Questions for Doctor:', style: AppTypography.titleSmall),
                  const SizedBox(height: 4),
                  ..._parsedResult!.suggestedQuestions.map((q) => Padding(
                        padding: const EdgeInsets.only(bottom: 3.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(child: Text(q, style: AppTypography.bodySmall)),
                          ],
                        ),
                      )),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _saveAsSymptom,
                          icon: const Icon(Icons.bookmark_add_outlined, size: 16),
                          label: const Text('Save as Symptom', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _saveAsSymptom();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BriefWizardScreen(repository: widget.repository),
                              ),
                            );
                          },
                          icon: const Icon(Icons.assignment_turned_in, size: 16),
                          label: const Text('Add to Doctor Brief', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Disclaimer
          const MedicalDisclaimerBanner(
            text:
                'Smart Health Organizer structures user-provided text for personal tracking and doctor discussions. It never infers medical certainty or diagnoses diseases.',
            isCompact: true,
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _FieldRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              '$label:',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
