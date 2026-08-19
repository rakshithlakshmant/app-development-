import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/empty_state_view.dart';
import 'brief_preview_screen.dart';

class SavedBriefsScreen extends StatelessWidget {
  final HealthRepository repository;

  const SavedBriefsScreen({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final briefs = repository.doctorBriefs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Doctor Briefs'),
      ),
      body: briefs.isEmpty
          ? const EmptyStateView(
              icon: Icons.assignment_outlined,
              title: 'No Saved Briefs Yet',
              description: 'Generated consultation summaries will appear here for easy reference.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: briefs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final brief = briefs[index];
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BriefPreviewScreen(
                          brief: brief,
                          repository: repository,
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(16),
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
                            Row(
                              children: [
                                const Icon(Icons.assignment_turned_in_rounded, color: AppColors.primary, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormatter.formatDateTime(brief.generatedAt),
                                  style: AppTypography.labelMedium.copyWith(color: AppColors.primaryDark),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.grey),
                              onPressed: () {
                                repository.deleteDoctorBrief(brief.id);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          brief.mainConcern,
                          style: AppTypography.titleSmall.copyWith(
                            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${brief.symptoms.length} symptoms • ${brief.vitals.length} vitals • ${brief.medications.length} meds • ${brief.questionsForDoctor.length} questions',
                          style: AppTypography.bodySmall.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
