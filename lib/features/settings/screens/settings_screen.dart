import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';

class SettingsScreen extends StatelessWidget {
  final HealthRepository repository;

  const SettingsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings & Preferences'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Competition Demo Controls Section
          Text('AppSprint 2026 Demo Controls', style: AppTypography.titleSmall.copyWith(color: AppColors.primary)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFCCFBF1),
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                  title: const Text('Load Aarav (32y) Demo Profile', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Populates symptoms, vitals, meds, records & appointment'),
                  onTap: () {
                    repository.loadDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Loaded full demo dataset for Aarav Sharma')),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDBEAFE),
                    child: Icon(Icons.family_restroom, color: AppColors.secondary),
                  ),
                  title: const Text('Load Mom (Caregiver Mode)', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Loads Sunita Sharma (58y) blood pressure & care data'),
                  onTap: () {
                    repository.loadMomDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Loaded Mom (Caregiver Mode) demo dataset')),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEE2E2),
                    child: Icon(Icons.refresh_rounded, color: AppColors.danger),
                  ),
                  title: const Text('Reset to Empty State', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.danger)),
                  subtitle: const Text('Clear all data to test clean onboarding & empty states'),
                  onTap: () {
                    repository.clearAllData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All data cleared. Showing fresh empty states.')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Privacy Notice
          const Text('Privacy & Offline Security', style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppColors.accent, size: 20),
                    SizedBox(width: 8),
                    Text('On-Device Data Storage', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.privacyNotice,
                  style: AppTypography.bodySmall.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Medical Responsibility
          const Text('Medical Responsibility Statement', style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.medical_information_outlined, color: AppColors.info, size: 20),
                    SizedBox(width: 8),
                    Text('Scope & Intended Purpose', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.generalMedicalDisclaimer,
                  style: AppTypography.bodySmall.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Center(
            child: Column(
              children: [
                Text(
                  '${AppStrings.appName} v1.0.0',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  '${AppStrings.competitionBadge} Healthcare Edition',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
