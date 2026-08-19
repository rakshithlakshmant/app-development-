import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';

class CaregiverSnapshotScreen extends StatelessWidget {
  final HealthRepository repository;

  const CaregiverSnapshotScreen({super.key, required this.repository});

  void _shareSnapshot(BuildContext context) {
    final patient = repository.activeProfile;
    final meds = repository.medications;
    final vitals = repository.vitals;
    final symptoms = repository.symptoms;
    final nextApp = repository.nextUpcomingAppointment;

    final buffer = StringBuffer();
    buffer.writeln('📋 CAREGIVER HEALTH SNAPSHOT');
    buffer.writeln('Patient: ${patient.name} (${patient.age}y, ${patient.relationship})');
    buffer.writeln('Blood Group: ${patient.bloodGroup}');
    buffer.writeln('Allergies: ${patient.allergies.join(", ")}');
    buffer.writeln();
    if (symptoms.isNotEmpty) {
      buffer.writeln('🩺 Recent Symptoms:');
      for (final s in symptoms) {
        buffer.writeln('• ${s.name} (${s.severity}/10) - ${s.trend}');
      }
      buffer.writeln();
    }
    if (vitals.isNotEmpty) {
      final v = vitals.first;
      buffer.writeln('📊 Latest Vitals (${DateFormatter.formatShortDate(v.recordedAt)}):');
      if (v.hasBP) buffer.writeln('• BP: ${v.systolicBP}/${v.diastolicBP} mmHg');
      if (v.heartRate != null) buffer.writeln('• Pulse: ${v.heartRate} bpm');
      buffer.writeln();
    }
    if (meds.isNotEmpty) {
      buffer.writeln('💊 Active Medication Schedule:');
      for (final m in meds) {
        buffer.writeln('• ${m.name} (${m.dosage}) - ${m.timesOfDay.join(", ")}');
      }
      buffer.writeln();
    }
    if (nextApp != null) {
      buffer.writeln('🗓️ Next Doctor Appointment:');
      buffer.writeln('• ${nextApp.doctorName} (${nextApp.specialty}) on ${DateFormatter.formatDateTime(nextApp.dateTime)}');
      buffer.writeln();
    }
    buffer.writeln('— Generated via CareBridge');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Caregiver Snapshot copied to clipboard! Ready to share.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = repository.activeProfile;
    final symptoms = repository.symptoms;
    final vitals = repository.vitals;
    final meds = repository.medications;
    final nextApp = repository.nextUpcomingAppointment;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Caregiver Snapshot'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share Snapshot',
            onPressed: () => _shareSnapshot(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Profile Switcher Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E3A8A), const Color(0xFF1E293B)]
                    : [const Color(0xFFDBEAFE), const Color(0xFFEFF6FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? const Color(0xFF1D4ED8) : const Color(0xFF93C5FD)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.family_restroom_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${active.name}'s Health Snapshot",
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Role: ${active.relationship} • ${active.age} years old • Blood: ${active.bloodGroup}',
                        style: AppTypography.bodySmall.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.swap_vert_rounded, color: AppColors.secondary),
                  tooltip: 'Switch Family Profile',
                  onSelected: (val) {
                    if (val == 'aarav') {
                      repository.loadDemoData();
                    } else if (val == 'mom') {
                      repository.loadMomDemoData();
                    }
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(value: 'aarav', child: Text('Switch to Aarav (Self)')),
                    PopupMenuItem(value: 'mom', child: Text("Switch to Mom (Sunita, 58y)")),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Symptoms Summary
          if (symptoms.isNotEmpty) ...[
            const Text('Reported Symptoms', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            ...symptoms.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.healing_rounded, size: 18, color: AppColors.getSeverityColor(s.severity)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${s.name} (${s.severity}/10) • ${s.trend} (${s.duration})',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
          ],

          // Vitals Summary
          const Text('Recent Vitals', style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          if (vitals.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monitor_heart_rounded, color: AppColors.secondary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      vitals.first.hasBP
                          ? 'Latest BP: ${vitals.first.systolicBP}/${vitals.first.diastolicBP} mmHg (${DateFormatter.getRelativeTime(vitals.first.recordedAt)})'
                          : 'Pulse: ${vitals.first.heartRate} bpm',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Medications Checklist
          const Text('Medication Adherence Schedule', style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          if (meds.isEmpty)
            const Text('No medications currently tracked.')
          else
            ...meds.map((m) {
              final time = m.timesOfDay.isNotEmpty ? m.timesOfDay.first : '09:00 AM';
              final isTaken = m.getTodayStatus(time) == 'taken';
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardDark : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${m.name} (${m.dosage})',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isTaken ? AppColors.accentContainer : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isTaken ? 'Taken Today' : 'Scheduled ($time)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isTaken ? const Color(0xFF065F46) : const Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 16),

          // Next Appointment
          if (nextApp != null) ...[
            const Text('Next Doctor Appointment', style: AppTypography.titleSmall),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${nextApp.doctorName} • ${nextApp.specialty}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormatter.formatDateTime(nextApp.dateTime)} at ${nextApp.location}',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Share Button
          ElevatedButton.icon(
            onPressed: () => _shareSnapshot(context),
            icon: const Icon(Icons.share_rounded),
            label: const Text('Copy & Share Caregiver Snapshot'),
          ),
        ],
      ),
    );
  }
}
