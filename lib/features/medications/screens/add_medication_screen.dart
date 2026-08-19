import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';

class AddMedicationScreen extends StatefulWidget {
  final HealthRepository repository;

  const AddMedicationScreen({super.key, required this.repository});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();

  String _frequency = 'Once daily';
  final List<String> _timesOfDay = ['09:00 AM'];
  final DateTime _startDate = DateTime.now();

  static const List<String> _frequencies = [
    'Once daily',
    'Twice daily',
    'Three times daily',
    'As needed (SOS)',
    'Weekly',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _addTimeSlot() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      final formatted = picked.format(context);
      if (!_timesOfDay.contains(formatted)) {
        setState(() => _timesOfDay.add(formatted));
      }
    }
  }

  void _saveMedication() {
    if (_formKey.currentState!.validate()) {
      widget.repository.addMedication(
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        frequency: _frequency,
        timesOfDay: _timesOfDay,
        startDate: _startDate,
        instructions: _instructionsController.text.trim(),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medication'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Medicine Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                hintText: 'e.g. Paracetamol, Amlodipine, Metformin',
                prefixIcon: Icon(Icons.medication_rounded),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter medicine name' : null,
            ),
            const SizedBox(height: 16),

            // Dosage
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(
                labelText: 'Dosage / Strength *',
                hintText: 'e.g. 500 mg (1 tablet), 5 ml, 1 capsule',
                prefixIcon: Icon(Icons.colorize_rounded),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter dosage' : null,
            ),
            const SizedBox(height: 16),

            // Frequency
            DropdownButtonFormField<String>(
              initialValue: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                prefixIcon: Icon(Icons.repeat_rounded),
              ),
              items: _frequencies.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _frequency = val;
                    if (val == 'Twice daily' && _timesOfDay.length < 2) {
                      _timesOfDay.add('09:00 PM');
                    } else if (val == 'Three times daily' && _timesOfDay.length < 3) {
                      _timesOfDay.addAll(['02:00 PM', '09:00 PM']);
                    }
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Dose Times
            const Text('Scheduled Dose Times', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ..._timesOfDay.map((time) {
                  return Chip(
                    label: Text(time, style: const TextStyle(fontWeight: FontWeight.w600)),
                    deleteIcon: _timesOfDay.length > 1 ? const Icon(Icons.close, size: 14) : null,
                    onDeleted: _timesOfDay.length > 1
                        ? () => setState(() => _timesOfDay.remove(time))
                        : null,
                    backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFCCFBF1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  );
                }),
                ActionChip(
                  avatar: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: const Text('Add Time', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  onPressed: _addTimeSlot,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Instructions / Timing Context
            TextFormField(
              controller: _instructionsController,
              decoration: const InputDecoration(
                labelText: 'Instructions / Food Timing',
                hintText: 'e.g. Take after breakfast with water, avoid alcohol',
                prefixIcon: Icon(Icons.restaurant_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveMedication,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Medication'),
            ),
          ],
        ),
      ),
    );
  }
}
