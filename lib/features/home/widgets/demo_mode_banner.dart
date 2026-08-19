import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../data/repositories/health_repository.dart';

class DemoModeBanner extends StatelessWidget {
  final HealthRepository repository;

  const DemoModeBanner({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final active = repository.activeProfile;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFBBF7D0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'DEMO PATIENT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 9.5,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Patient: ${active.name} (${active.relationship}) • Fictional Demo',
              style: AppTypography.labelMedium.copyWith(
                color: isDark ? AppColors.textPrimaryDark : const Color(0xFF166534),
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Switch Demo Dataset',
            icon: const Icon(Icons.swap_horiz_rounded, size: 20, color: AppColors.primary),
            onSelected: (value) {
              if (value == 'aarav') {
                repository.loadDemoData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Loaded Aarav Sharma (32 y/o) Demo Dataset')),
                );
              } else if (value == 'mom') {
                repository.loadMomDemoData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Loaded Mom (Sunita Sharma, 58 y/o) Dataset")),
                );
              } else if (value == 'reset') {
                repository.clearAllData();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reset to empty onboarding state')),
                );
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'aarav',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 18, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Load Aarav (32 y/o) Full Demo'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'mom',
                child: Row(
                  children: [
                    Icon(Icons.family_restroom, size: 18, color: AppColors.secondary),
                    SizedBox(width: 8),
                    Text("Load Mom (Caregiver Mode)"),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    Icon(Icons.restart_alt, size: 18, color: AppColors.danger),
                    SizedBox(width: 8),
                    Text('Reset to Empty State'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
