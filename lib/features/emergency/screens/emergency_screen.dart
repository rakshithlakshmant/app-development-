import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';

class EmergencyScreen extends StatelessWidget {
  final HealthRepository repository;

  const EmergencyScreen({super.key, required this.repository});

  void _showSimulatedCallDialog(BuildContext context, String title, String number) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.phone_in_talk_rounded, color: AppColors.emergencyRed),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Text(
          'In a production environment, this triggers an immediate emergency phone call to: $number\n\nAlways follow instructions provided by certified emergency medical personnel.',
          style: const TextStyle(height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final patient = repository.activeProfile;
    final meds = repository.medications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Medical ID'),
        backgroundColor: AppColors.emergencyRed,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Emergency Header Warning
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.emergencyRed,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'MEDICAL EMERGENCY ASSISTANCE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  AppStrings.emergencySafetyNotice,
                  style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 1-Tap Emergency Call Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _showSimulatedCallDialog(
                    context,
                    'Calling Emergency Services',
                    '112 (National Emergency Helpline — India)',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emergencyRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.emergency_rounded, size: 20),
                          SizedBox(width: 6),
                          Text('CALL 112', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Emergency Assistance — India',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _showSimulatedCallDialog(
                      context,
                      'Calling ICE Contact: ${patient.emergencyContactName}',
                      patient.emergencyContactPhone,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.emergencyRed,
                    side: const BorderSide(color: AppColors.emergencyRed, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone_rounded, size: 18),
                          SizedBox(width: 6),
                          Text('ICE CONTACT', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        patient.emergencyContactName,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Medical ID Card
          const Text('Emergency Medical ID Card', style: AppTypography.titleMedium),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      patient.name,
                      style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.dangerContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Blood: ${patient.bloodGroup}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.danger, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${patient.age} yrs • ${patient.gender}',
                  style: AppTypography.bodySmall.copyWith(color: Colors.grey),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),

                // Allergies
                const Text('⚠️ Known Allergies:', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.emergencyRed, fontSize: 12)),
                const SizedBox(height: 4),
                patient.allergies.isNotEmpty
                    ? Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: patient.allergies.map((a) {
                          return Chip(
                            label: Text(a, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                            backgroundColor: isDark ? const Color(0xFF3F1D1D) : const Color(0xFFFEE2E2),
                          );
                        }).toList(),
                      )
                    : const Text('None reported', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 12),

                // Emergency Contact
                const Text('👤 Primary Emergency Contact (ICE):', style: AppTypography.labelMedium),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${patient.emergencyContactName} (${patient.emergencyContactRelation})',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          Text(
                            patient.emergencyContactPhone,
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.phone, color: AppColors.success),
                        onPressed: () => _showSimulatedCallDialog(
                          context,
                          'Calling ${patient.emergencyContactName}',
                          patient.emergencyContactPhone,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Current Active Medications
                if (meds.isNotEmpty) ...[
                  const Text('💊 Current Active Medications:', style: AppTypography.labelMedium),
                  const SizedBox(height: 4),
                  ...meds.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 2.0),
                        child: Text('• ${m.name} (${m.dosage}) - ${m.frequency}', style: const TextStyle(fontSize: 12)),
                      )),
                  const SizedBox(height: 12),
                ],

                // Past Conditions
                if (patient.chronicConditions.isNotEmpty) ...[
                  const Text('📋 Chronic Conditions / History:', style: AppTypography.labelMedium),
                  const SizedBox(height: 4),
                  ...patient.chronicConditions.map((c) => Text('• $c', style: const TextStyle(fontSize: 12))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // User-Entered Disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'All information in this Emergency ID is voluntarily provided by the user. CareBridge organizes self-reported information and does not dispatch emergency services. In a medical crisis, immediately dial 112.',
              style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
