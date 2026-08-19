import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/symptom_model.dart';
import '../../../data/repositories/health_repository.dart';
import '../widgets/severity_slider.dart';
import '../../../shared/widgets/safety_warning_dialog.dart';

class AddEditSymptomScreen extends StatefulWidget {
  final HealthRepository repository;
  final Symptom? existingSymptom;

  const AddEditSymptomScreen({
    super.key,
    required this.repository,
    this.existingSymptom,
  });

  @override
  State<AddEditSymptomScreen> createState() => _AddEditSymptomScreenState();
}

class _AddEditSymptomScreenState extends State<AddEditSymptomScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _triggerController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _category = 'Pain';
  DateTime _startDate = DateTime.now();
  int _severity = 5;
  String _frequency = 'Intermittent';
  String _trend = 'Stable';

  static const List<String> _categories = [
    'Pain',
    'General',
    'Respiratory',
    'Digestive',
    'Sleep',
    'Skin',
    'Mental wellbeing',
    'Other',
  ];

  static const List<String> _frequencies = ['Constant', 'Intermittent', 'Occasional'];
  static const List<String> _trends = ['Improving', 'Stable', 'Worsening'];

  @override
  void initState() {
    super.initState();
    if (widget.existingSymptom != null) {
      final s = widget.existingSymptom!;
      _nameController.text = s.name;
      _category = s.category;
      _startDate = s.startDate;
      _durationController.text = s.duration;
      _severity = s.severity;
      _frequency = s.frequency;
      _trend = s.trend;
      _triggerController.text = s.trigger;
      _notesController.text = s.notes;
    } else {
      _durationController.text = '2 days';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _triggerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  void _saveSymptom() {
    if (_formKey.currentState!.validate()) {
      if (widget.existingSymptom != null) {
        widget.repository.updateSymptom(
          widget.existingSymptom!.copyWith(
            name: _nameController.text.trim(),
            category: _category,
            startDate: _startDate,
            duration: _durationController.text.trim(),
            severity: _severity,
            frequency: _frequency,
            trend: _trend,
            trigger: _triggerController.text.trim(),
            notes: _notesController.text.trim(),
          ),
        );
      } else {
        widget.repository.addSymptom(
          name: _nameController.text.trim(),
          category: _category,
          startDate: _startDate,
          duration: _durationController.text.trim(),
          severity: _severity,
          frequency: _frequency,
          trend: _trend,
          trigger: _triggerController.text.trim(),
          notes: _notesController.text.trim(),
        );
      }

      // If severe, show gentle safety notice
      if (_severity >= 8) {
        SafetyWarningDialog.show(
          context,
          title: 'High Severity Logged',
          message:
              'You recorded a symptom severity of $_severity/10. If you experience sudden, severe, or worsening symptoms such as chest pressure, acute shortness of breath, or sudden weakness, please seek immediate emergency care.',
        ).then((_) {
          if (mounted) Navigator.of(context).pop();
        });
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingSymptom != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Symptom' : 'Log Symptom'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Symptom Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Symptom Name *',
                hintText: 'e.g. Tension Headache, Dry Cough, Nausea',
                prefixIcon: Icon(Icons.healing_rounded),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter symptom name' : null,
            ),
            const SizedBox(height: 16),

            // Category Chips
            const Text('Category', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final isSelected = _category == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppColors.primaryContainer,
                  onSelected: (selected) {
                    if (selected) setState(() => _category = cat);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Severity Slider
            SeveritySliderWidget(
              severity: _severity,
              onChanged: (val) => setState(() => _severity = val),
            ),
            const SizedBox(height: 20),

            // Start Date & Duration
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Started On',
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                      ),
                      child: Text(
                        DateFormatter.formatDate(_startDate),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _durationController,
                    decoration: const InputDecoration(
                      labelText: 'Duration',
                      hintText: 'e.g. 4 days',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Pattern / Frequency
            const Text('Pattern / Frequency', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: _frequencies
                  .map((f) => ButtonSegment<String>(value: f, label: Text(f, style: const TextStyle(fontSize: 12))))
                  .toList(),
              selected: {_frequency},
              onSelectionChanged: (set) => setState(() => _frequency = set.first),
            ),
            const SizedBox(height: 16),

            // Trend
            const Text('Trend', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: _trends
                  .map((t) => ButtonSegment<String>(value: t, label: Text(t, style: const TextStyle(fontSize: 12))))
                  .toList(),
              selected: {_trend},
              onSelectionChanged: (set) => setState(() => _trend = set.first),
            ),
            const SizedBox(height: 16),

            // Trigger or Context
            TextFormField(
              controller: _triggerController,
              decoration: const InputDecoration(
                labelText: 'Triggers or Context (Optional)',
                hintText: 'e.g. Worse with bright screens, after spicy meals',
                prefixIcon: Icon(Icons.lightbulb_outline_rounded),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Additional Notes (Optional)',
                hintText: 'Describe sensations, location, or self-care steps taken',
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveSymptom,
              icon: const Icon(Icons.check_rounded),
              label: Text(isEdit ? 'Update Symptom' : 'Save Symptom to Timeline'),
            ),
          ],
        ),
      ),
    );
  }
}
