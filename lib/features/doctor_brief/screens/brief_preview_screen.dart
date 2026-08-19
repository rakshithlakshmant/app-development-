import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/doctor_brief_model.dart';
import '../../../data/repositories/health_repository.dart';
import '../widgets/brief_section_card.dart';
import '../../../shared/widgets/medical_disclaimer_banner.dart';
import 'saved_briefs_screen.dart';

class BriefPreviewScreen extends StatelessWidget {
  final DoctorBrief brief;
  final HealthRepository repository;

  const BriefPreviewScreen({
    super.key,
    required this.brief,
    required this.repository,
  });

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: brief.toShareableText()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Doctor Brief copied to clipboard!'),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showShareModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.share_rounded, color: AppColors.primary),
                SizedBox(width: 10),
                Text('Share Doctor Brief', style: AppTypography.titleLarge),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Select how you would like to share your structured consultation summary with your healthcare professional.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDCFCE7),
                child: Icon(Icons.chat_bubble_outline_rounded, color: Color(0xFF16A34A)),
              ),
              title: const Text('Share via Messaging / WhatsApp'),
              subtitle: const Text('Formatted clinical text ready to send directly'),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: brief.toShareableText()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Expanded(child: Text('Doctor Brief formatted & copied! Ready to paste into WhatsApp/SMS.')),
                      ],
                    ),
                    backgroundColor: const Color(0xFF16A34A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDBEAFE),
                child: Icon(Icons.email_outlined, color: AppColors.secondary),
              ),
              title: const Text('Email to Clinic / Hospital Desk'),
              subtitle: const Text('Attach consultation summary to clinic email'),
              onTap: () {
                Navigator.pop(ctx);
                Clipboard.setData(ClipboardData(text: brief.toShareableText()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.email_outlined, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Expanded(child: Text('Doctor Brief copied! Ready to paste into your email draft.')),
                      ],
                    ),
                    backgroundColor: AppColors.secondary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFF1F5F9),
                child: Icon(Icons.copy_rounded, color: AppColors.primary),
              ),
              title: const Text('Copy to Clipboard'),
              subtitle: const Text('Paste into patient portal or notes'),
              onTap: () {
                Navigator.pop(ctx);
                _copyToClipboard(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPrintDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.print_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Print Consultation Summary'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Print-Friendly View Generated for Healthcare Consultation.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text('Patient: ${brief.patientName} (${brief.patientAge}y, ${brief.bloodGroup})'),
            Text('Date: ${DateFormatter.formatDateTime(brief.generatedAt)}'),
            Text('Primary Concern: ${brief.mainConcern}'),
            const SizedBox(height: 12),
            const Text(
              'In production mode, this generates a high-resolution PDF for the clinical chart or physical consultation intake.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _copyToClipboard(context);
            },
            icon: const Icon(Icons.check, size: 16),
            label: const Text('Copy Formatted Text'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Brief'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_special_outlined),
            tooltip: 'Saved Briefs',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SavedBriefsScreen(repository: repository),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.print_outlined),
            tooltip: 'Print / Export',
            onPressed: () => _showPrintDialog(context),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          border: Border(top: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isDark ? 50 : 15),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyToClipboard(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Brief'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showShareModal(context),
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share with Doctor'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Patient Header Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF134E4A), const Color(0xFF1E293B)]
                      : [const Color(0xFFCCFBF1), const Color(0xFFEFF6FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF0F766E) : const Color(0xFF99F6E4),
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
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.assignment_turned_in, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'CAREBRIDGE DOCTOR BRIEF',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.black26 : Colors.white70,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          DateFormatter.formatShortDate(brief.generatedAt),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    brief.patientName,
                    style: AppTypography.displayMedium.copyWith(
                      color: isDark ? Colors.white : AppColors.textPrimaryLight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${brief.patientAge} years old • ${brief.patientGender} • Blood Group: ${brief.bloodGroup}',
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (brief.allergies.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      children: brief.allergies.map((a) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.emergencyRed.withAlpha(isDark ? 60 : 30),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.emergencyRed.withAlpha(100)),
                          ),
                          child: Text(
                            '⚠️ Allergy: $a',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.emergencyRed),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Main Reason for Consultation
            BriefSectionCard(
              title: 'Primary Concern',
              icon: Icons.flag_rounded,
              iconColor: AppColors.danger,
              child: Text(
                brief.mainConcern,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Symptoms Timeline
            if (brief.symptoms.isNotEmpty) ...[
              BriefSectionCard(
                title: 'Symptom Timeline & Severity',
                icon: Icons.healing_rounded,
                iconColor: AppColors.warning,
                child: Column(
                  children: brief.symptoms.map((s) {
                    final sevColor = AppColors.getSeverityColor(s.severity);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.name,
                                style: AppTypography.titleSmall.copyWith(
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: sevColor.withAlpha(40),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Severity: ${s.severity}/10',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: sevColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '• Started: ${DateFormatter.formatDate(s.startDate)} (${s.duration})',
                            style: AppTypography.bodySmall,
                          ),
                          Text(
                            '• Pattern: ${s.frequency} • Trend: ${s.trend}',
                            style: AppTypography.bodySmall,
                          ),
                          if (s.trigger.isNotEmpty)
                            Text(
                              '• Context/Trigger: ${s.trigger}',
                              style: AppTypography.bodySmall,
                            ),
                          if (s.notes.isNotEmpty)
                            Text(
                              '• Notes: ${s.notes}',
                              style: AppTypography.bodySmall.copyWith(fontStyle: FontStyle.italic),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Vitals Snapshot
            if (brief.vitals.isNotEmpty) ...[
              BriefSectionCard(
                title: 'Recent Vitals Snapshot',
                icon: Icons.monitor_heart_rounded,
                iconColor: AppColors.secondary,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...brief.vitals.map((v) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Recorded: ${DateFormatter.formatDateTime(v.recordedAt)}',
                              style: AppTypography.labelSmall.copyWith(color: AppColors.info),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                if (v.hasBP) Text('• BP: ${v.systolicBP}/${v.diastolicBP} mmHg', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                if (v.heartRate != null) Text('• Pulse: ${v.heartRate} bpm', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                if (v.spo2 != null) Text('• SpO2: ${v.spo2}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                if (v.temperature != null) Text('• Temp: ${v.temperature}°F', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                                if (v.weight != null) Text('• Weight: ${v.weight} kg', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 4),
                    const Text(
                      '* All vitals are user-entered measurements.',
                      style: TextStyle(fontSize: 10.5, fontStyle: FontStyle.italic, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Current Medications
            if (brief.medications.isNotEmpty) ...[
              BriefSectionCard(
                title: 'Current Medications',
                icon: Icons.medication_rounded,
                iconColor: AppColors.accent,
                child: Column(
                  children: brief.medications.map((m) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.circle, size: 8, color: AppColors.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${m.name} (${m.dosage})',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                                Text(
                                  'Frequency: ${m.frequency} • ${m.instructions}',
                                  style: AppTypography.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Questions for Doctor
            if (brief.questionsForDoctor.isNotEmpty) ...[
              BriefSectionCard(
                title: 'Questions for Doctor',
                icon: Icons.help_outline_rounded,
                iconColor: const Color(0xFF8B5CF6),
                child: Column(
                  children: brief.questionsForDoctor.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEDE9FE),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${entry.key + 1}',
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF6D28D9)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Additional Notes
            if (brief.additionalNotes.isNotEmpty) ...[
              BriefSectionCard(
                title: 'Patient Notes',
                icon: Icons.note_alt_outlined,
                iconColor: AppColors.info,
                child: Text(
                  brief.additionalNotes,
                  style: AppTypography.bodyMedium,
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Non-Diagnostic Safety Disclaimer
            const MedicalDisclaimerBanner(
              text: AppStrings.doctorBriefDisclaimer,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
