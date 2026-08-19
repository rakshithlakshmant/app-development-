import 'package:flutter/material.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';

class AddAppointmentScreen extends StatefulWidget {
  final HealthRepository repository;

  const AddAppointmentScreen({super.key, required this.repository});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _doctorController = TextEditingController();
  final TextEditingController _specialtyController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 30);

  @override
  void dispose() {
    _doctorController.dispose();
    _specialtyController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _saveAppointment() {
    if (_formKey.currentState!.validate()) {
      final combinedDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      widget.repository.addAppointment(
        doctorName: _doctorController.text.trim(),
        specialty: _specialtyController.text.trim().isNotEmpty
            ? _specialtyController.text.trim()
            : 'Specialist',
        dateTime: combinedDateTime,
        location: _locationController.text.trim().isNotEmpty
            ? _locationController.text.trim()
            : 'Clinic / Teleconsult',
        notes: _notesController.text.trim(),
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Doctor Appointment'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Doctor Name
            TextFormField(
              controller: _doctorController,
              decoration: const InputDecoration(
                labelText: 'Doctor / Clinic Name *',
                hintText: 'e.g. Dr. Ananya Sharma, MD',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter doctor name' : null,
            ),
            const SizedBox(height: 16),

            // Specialty
            TextFormField(
              controller: _specialtyController,
              decoration: const InputDecoration(
                labelText: 'Medical Specialty *',
                hintText: 'e.g. Neurologist, Cardiologist, General Physician',
                prefixIcon: Icon(Icons.medical_services_outlined),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter specialty' : null,
            ),
            const SizedBox(height: 16),

            // Date & Time
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                      ),
                      child: Text(DateFormatter.formatDate(_selectedDate), style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _pickTime,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        prefixIcon: Icon(Icons.access_time_rounded, size: 18),
                      ),
                      child: Text(_selectedTime.format(context), style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Location
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Clinic / Hospital Location',
                hintText: 'e.g. City Care Specialty Hospital, Suite 402',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // Notes / Questions
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Consultation Goals / Notes',
                hintText: 'e.g. Discuss headache triggers, review lab report.',
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveAppointment,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Appointment'),
            ),
          ],
        ),
      ),
    );
  }
}
