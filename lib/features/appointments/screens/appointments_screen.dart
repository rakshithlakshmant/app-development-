import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/appointment_model.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../screens/add_appointment_screen.dart';
import '../../doctor_brief/screens/brief_wizard_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  final HealthRepository repository;

  const AppointmentsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allApps = repository.appointments;
    final upcoming = allApps.where((a) => !a.isCompleted && a.dateTime.isAfter(DateTime.now().subtract(const Duration(hours: 2)))).toList();
    final past = allApps.where((a) => a.isCompleted || a.dateTime.isBefore(DateTime.now().subtract(const Duration(hours: 2)))).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Appointments'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add Appointment',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddAppointmentScreen(repository: repository),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddAppointmentScreen(repository: repository),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Appointment'),
        backgroundColor: const Color(0xFF8B5CF6),
        foregroundColor: Colors.white,
      ),
      body: allApps.isEmpty
          ? EmptyStateView(
              icon: Icons.event_available_outlined,
              title: 'No Appointments Scheduled',
              description: 'Keep track of upcoming doctor visits, locations, and prepare your Doctor Brief beforehand.',
              buttonLabel: 'Add Appointment',
              onButtonPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddAppointmentScreen(repository: repository),
                  ),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              children: [
                if (upcoming.isNotEmpty) ...[
                  const Text('Upcoming Consultations', style: AppTypography.titleMedium),
                  const SizedBox(height: 10),
                  ...upcoming.map((app) => _AppointmentCard(app: app, repository: repository, isDark: isDark)),
                  const SizedBox(height: 20),
                ],
                if (past.isNotEmpty) ...[
                  const Text('Past Consultations', style: AppTypography.titleMedium),
                  const SizedBox(height: 10),
                  ...past.map((app) => _AppointmentCard(app: app, repository: repository, isDark: isDark, isPast: true)),
                ],
              ],
            ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment app;
  final HealthRepository repository;
  final bool isDark;
  final bool isPast;

  const _AppointmentCard({
    required this.app,
    required this.repository,
    required this.isDark,
    this.isPast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPast
              ? (isDark ? AppColors.borderDark : AppColors.borderLight)
              : (isDark ? const Color(0xFF4C1D95) : const Color(0xFFDDD6FE)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isPast
                      ? (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9))
                      : const Color(0xFF8B5CF6).withAlpha(isDark ? 50 : 25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.medical_services_rounded,
                  color: isPast ? Colors.grey : const Color(0xFF8B5CF6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.doctorName,
                      style: AppTypography.titleMedium.copyWith(
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.specialty,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isPast ? Colors.grey : const Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          DateFormatter.formatDateTime(app.dateTime),
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                    if (app.location.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 13, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              app.location,
                              style: AppTypography.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 20, color: Colors.grey),
                onSelected: (val) {
                  if (val == 'toggle') {
                    repository.toggleAppointmentComplete(app.id);
                  } else if (val == 'delete') {
                    repository.deleteAppointment(app.id);
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(app.isCompleted ? 'Mark as Upcoming' : 'Mark as Completed'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: AppColors.danger)),
                  ),
                ],
              ),
            ],
          ),
          if (!isPast) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Generate Doctor Brief for this visit:',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BriefWizardScreen(repository: repository),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.assignment_turned_in, size: 14),
                  label: const Text('Prepare Brief', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
