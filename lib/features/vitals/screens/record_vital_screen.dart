import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/medical_disclaimer_banner.dart';

class RecordVitalScreen extends StatefulWidget {
  final HealthRepository repository;

  const RecordVitalScreen({super.key, required this.repository});

  @override
  State<RecordVitalScreen> createState() => _RecordVitalScreenState();
}

class _RecordVitalScreenState extends State<RecordVitalScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _systolicController = TextEditingController();
  final TextEditingController _diastolicController = TextEditingController();
  final TextEditingController _hrController = TextEditingController();
  final TextEditingController _spo2Controller = TextEditingController();
  final TextEditingController _tempController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final DateTime _recordedAt = DateTime.now();

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _hrController.dispose();
    _spo2Controller.dispose();
    _tempController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveVitals() {
    final sys = int.tryParse(_systolicController.text.trim());
    final dia = int.tryParse(_diastolicController.text.trim());
    final hr = int.tryParse(_hrController.text.trim());
    final spo2 = double.tryParse(_spo2Controller.text.trim());
    final temp = double.tryParse(_tempController.text.trim());
    final wt = double.tryParse(_weightController.text.trim());

    if (sys == null && dia == null && hr == null && spo2 == null && temp == null && wt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter at least one health measurement.')),
      );
      return;
    }

    widget.repository.addVital(
      systolicBP: sys,
      diastolicBP: dia,
      heartRate: hr,
      spo2: spo2,
      temperature: temp,
      weight: wt,
      notes: _notesController.text.trim(),
      recordedAt: _recordedAt,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Vitals'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const MedicalDisclaimerBanner(
              text: AppStrings.vitalsManualNotice,
              isCompact: true,
            ),
            const SizedBox(height: 16),

            // Blood Pressure Section
            const Text('Blood Pressure (BP)', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _systolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Systolic',
                      hintText: 'e.g. 120',
                      suffixText: 'mmHg',
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text('/', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _diastolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Diastolic',
                      hintText: 'e.g. 80',
                      suffixText: 'mmHg',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Heart Rate & SpO2
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hrController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Heart Rate',
                      hintText: 'e.g. 72',
                      suffixText: 'bpm',
                      prefixIcon: Icon(Icons.favorite_rounded, color: AppColors.danger),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _spo2Controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Oxygen SpO2',
                      hintText: 'e.g. 98',
                      suffixText: '%',
                      prefixIcon: Icon(Icons.air_rounded, color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Temperature & Weight
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _tempController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Body Temp',
                      hintText: 'e.g. 98.6',
                      suffixText: '°F',
                      prefixIcon: Icon(Icons.thermostat_rounded, color: AppColors.warning),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight',
                      hintText: 'e.g. 68.5',
                      suffixText: 'kg',
                      prefixIcon: Icon(Icons.fitness_center_rounded, color: AppColors.secondary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Context Notes
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Measurement Context / Notes',
                hintText: 'e.g. Resting morning reading before coffee',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveVitals,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Vitals'),
            ),
          ],
        ),
      ),
    );
  }
}
