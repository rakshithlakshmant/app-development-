import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/today_medications_card.dart';
import '../widgets/recent_symptoms_card.dart';
import '../widgets/recent_vitals_card.dart';
import '../widgets/upcoming_appointment_card.dart';
import '../../doctor_brief/screens/brief_wizard_screen.dart';
import '../../symptoms/screens/symptoms_screen.dart';
import '../../symptoms/screens/add_edit_symptom_screen.dart';
import '../../vitals/screens/vitals_screen.dart';
import '../../vitals/screens/record_vital_screen.dart';
import '../../medications/screens/medications_screen.dart';
import '../../medications/screens/add_medication_screen.dart';
import '../../records/screens/add_record_screen.dart';
import '../../appointments/screens/appointments_screen.dart';
import '../../smart_organizer/screens/smart_organizer_screen.dart';
import '../../emergency/screens/emergency_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../settings/screens/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final HealthRepository repository;
  final VoidCallback onNavigateToTimeline;

  const HomeScreen({
    super.key,
    required this.repository,
    required this.onNavigateToTimeline,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final patient = repository.activeProfile;

    final quickActionItems = [
      QuickActionItem(
        title: 'Log Symptom',
        icon: Icons.healing_rounded,
        color: AppColors.warning,
        bgColor: const Color(0xFFFEF3C7),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AddEditSymptomScreen(repository: repository)),
          );
        },
      ),
      QuickActionItem(
        title: 'Record Vitals',
        icon: Icons.monitor_heart_rounded,
        color: AppColors.secondary,
        bgColor: const Color(0xFFDBEAFE),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => RecordVitalScreen(repository: repository)),
          );
        },
      ),
      QuickActionItem(
        title: 'Add Medicine',
        icon: Icons.medication_rounded,
        color: AppColors.accent,
        bgColor: const Color(0xFFD1FAE5),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AddMedicationScreen(repository: repository)),
          );
        },
      ),
      QuickActionItem(
        title: 'Add Record',
        icon: Icons.description_rounded,
        color: AppColors.info,
        bgColor: const Color(0xFFE0F2FE),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AddRecordScreen(repository: repository)),
          );
        },
      ),
      QuickActionItem(
        title: 'AI Organizer',
        icon: Icons.auto_awesome_rounded,
        color: AppColors.primary,
        bgColor: const Color(0xFFCCFBF1),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => SmartHealthOrganizerScreen(repository: repository)),
          );
        },
      ),
      QuickActionItem(
        title: 'Emergency ID',
        icon: Icons.emergency_rounded,
        color: AppColors.emergencyRed,
        bgColor: const Color(0xFFFEE2E2),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => EmergencyScreen(repository: repository)),
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            Text(
              AppStrings.appName,
              style: AppTypography.titleLarge.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                '2026',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => SettingsScreen(repository: repository)),
              );
            },
          ),
          InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfileScreen(repository: repository)),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  patient.name.isNotEmpty ? patient.name[0].toUpperCase() : 'A',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => repository.refresh(),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Demo Preset Banner
            DemoModeBanner(repository: repository),

            // Hero Greeting
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateFormatter.getGreeting()}, ${patient.name.split(" ").first}.',
                    style: AppTypography.displayMedium.copyWith(
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.homeSubtitle,
                    style: AppTypography.bodyMedium.copyWith(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // PRIMARY HERO CTA: CREATE DOCTOR BRIEF
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BriefWizardScreen(repository: repository),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0D9488), Color(0xFF0F766E), Color(0xFF1E3A8A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(isDark ? 60 : 70),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'KEY DIFFERENTIATOR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 9.5,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Generate Doctor Brief',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Transform symptoms, vitals & medicines into a structured consultation summary.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(40),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Actions Grid
            QuickActionsGrid(items: quickActionItems),
            const SizedBox(height: 20),

            // Today's Medications
            TodayMedicationsCard(
              repository: repository,
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => MedicationsScreen(repository: repository)),
                );
              },
            ),
            const SizedBox(height: 20),

            // Recent Symptoms
            RecentSymptomsCard(
              repository: repository,
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => SymptomsScreen(repository: repository)),
                );
              },
              onAddSymptom: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AddEditSymptomScreen(repository: repository)),
                );
              },
            ),
            const SizedBox(height: 20),

            // Recent Vitals
            RecentVitalsCard(
              repository: repository,
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => VitalsScreen(repository: repository)),
                );
              },
              onAddVital: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => RecordVitalScreen(repository: repository)),
                );
              },
            ),
            const SizedBox(height: 20),

            // Upcoming Appointment
            UpcomingAppointmentCard(
              repository: repository,
              onSeeAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AppointmentsScreen(repository: repository)),
                );
              },
              onPrepareDoctorBrief: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => BriefWizardScreen(repository: repository)),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
