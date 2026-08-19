import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';

class AddRecordScreen extends StatefulWidget {
  final HealthRepository repository;

  const AddRecordScreen({super.key, required this.repository});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _providerController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String _category = 'Lab Report';
  DateTime _recordDate = DateTime.now();
  final String _fileType = 'PDF';

  static const List<String> _categories = [
    'Lab Report',
    'Prescription',
    'Doctor Note',
    'Vaccination Record',
    'Medical Document',
    'Other',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _providerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recordDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 3)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _recordDate = picked);
    }
  }

  void _saveRecord() {
    if (_formKey.currentState!.validate()) {
      widget.repository.addRecord(
        title: _titleController.text.trim(),
        category: _category,
        recordDate: _recordDate,
        providerName: _providerController.text.trim().isNotEmpty
            ? _providerController.text.trim()
            : 'Healthcare Provider',
        summaryNotes: _notesController.text.trim(),
        fileType: _fileType,
        simulatedFileSize: '1.2 MB',
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Health Record'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Document / Test Title *',
                hintText: 'e.g. Lipid Profile, MRI Brain, Dental X-Ray',
                prefixIcon: Icon(Icons.description_rounded),
              ),
              validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter document title' : null,
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.folder_open_rounded),
              ),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
            const SizedBox(height: 16),

            // Provider / Hospital Name
            TextFormField(
              controller: _providerController,
              decoration: const InputDecoration(
                labelText: 'Clinic / Diagnostic Center / Doctor',
                hintText: 'e.g. Apex Diagnostic Center, Dr. Mehta',
                prefixIcon: Icon(Icons.local_hospital_rounded),
              ),
            ),
            const SizedBox(height: 16),

            // Date Picker
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Record / Test Date',
                  prefixIcon: Icon(Icons.calendar_today_rounded, size: 18),
                ),
                child: Text(
                  DateFormatter.formatDate(_recordDate),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Simulated Attachment
            const Text('Attach Document / File', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderLight, style: BorderStyle.solid),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.info.withAlpha(isDark ? 50 : 25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.info, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Local Document Attached', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text('Stored offline securely on device (1.2 MB PDF)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: AppColors.accent, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Key Findings / Summary Notes',
                hintText: 'e.g. All counts normal, cholesterol borderline, recommended follow-up in 6 months.',
              ),
            ),
            const SizedBox(height: 24),

            // Save Button
            ElevatedButton.icon(
              onPressed: _saveRecord,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Save Health Record'),
            ),
          ],
        ),
      ),
    );
  }
}
