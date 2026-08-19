import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/medical_disclaimer_banner.dart';
import 'record_vital_screen.dart';

class VitalsScreen extends StatelessWidget {
  final HealthRepository repository;

  const VitalsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final vitals = repository.vitals;
    final latest = repository.latestVital;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vitals Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Record Vitals',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RecordVitalScreen(repository: repository),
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
              builder: (_) => RecordVitalScreen(repository: repository),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Record Vitals'),
        backgroundColor: AppColors.secondary,
        foregroundColor: Colors.white,
      ),
      body: vitals.isEmpty
          ? EmptyStateView(
              icon: Icons.monitor_heart_outlined,
              title: 'No Vitals Recorded',
              description: 'Manually record your blood pressure, pulse, SpO2 or weight for doctor consultations.',
              buttonLabel: 'Record Vitals',
              onButtonPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecordVitalScreen(repository: repository),
                  ),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              children: [
                const MedicalDisclaimerBanner(
                  text: AppStrings.vitalsManualNotice,
                  isCompact: true,
                ),
                const SizedBox(height: 16),

                // Latest Summary Header
                if (latest != null) ...[
                  Text(
                    'Latest Measurement',
                    style: AppTypography.titleMedium.copyWith(
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.5,
                    children: [
                      if (latest.hasBP)
                        _VitalMetricTile(
                          title: 'Blood Pressure',
                          value: '${latest.systolicBP}/${latest.diastolicBP}',
                          unit: 'mmHg',
                          icon: Icons.speed_rounded,
                          color: AppColors.secondary,
                          isDark: isDark,
                        ),
                      if (latest.heartRate != null)
                        _VitalMetricTile(
                          title: 'Heart Rate',
                          value: '${latest.heartRate}',
                          unit: 'bpm',
                          icon: Icons.favorite_rounded,
                          color: AppColors.danger,
                          isDark: isDark,
                        ),
                      if (latest.spo2 != null)
                        _VitalMetricTile(
                          title: 'Oxygen (SpO2)',
                          value: '${latest.spo2?.toStringAsFixed(0)}',
                          unit: '%',
                          icon: Icons.air_rounded,
                          color: AppColors.primary,
                          isDark: isDark,
                        ),
                      if (latest.temperature != null)
                        _VitalMetricTile(
                          title: 'Body Temp',
                          value: '${latest.temperature}',
                          unit: '°F',
                          icon: Icons.thermostat_rounded,
                          color: AppColors.warning,
                          isDark: isDark,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // History List
                Text(
                  'Measurement History (${vitals.length})',
                  style: AppTypography.titleMedium.copyWith(
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vitals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final v = vitals[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormatter.formatDateTime(v.recordedAt),
                                style: AppTypography.titleSmall.copyWith(
                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
                                onPressed: () => repository.deleteVital(v.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              if (v.hasBP) Text('• BP: ${v.systolicBP}/${v.diastolicBP} mmHg', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (v.heartRate != null) Text('• HR: ${v.heartRate} bpm', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (v.spo2 != null) Text('• SpO2: ${v.spo2}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (v.temperature != null) Text('• Temp: ${v.temperature}°F', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (v.weight != null) Text('• Weight: ${v.weight} kg', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            ],
                          ),
                          if (v.notes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Notes: ${v.notes}',
                              style: AppTypography.bodySmall.copyWith(
                                fontStyle: FontStyle.italic,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _VitalMetricTile extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _VitalMetricTile({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
