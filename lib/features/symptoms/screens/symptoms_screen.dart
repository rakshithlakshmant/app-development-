import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/empty_state_view.dart';
import 'add_edit_symptom_screen.dart';

class SymptomsScreen extends StatefulWidget {
  final HealthRepository repository;

  const SymptomsScreen({super.key, required this.repository});

  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allSymptoms = widget.repository.symptoms;
    final filtered = _selectedCategory == 'All'
        ? allSymptoms
        : allSymptoms.where((s) => s.category == _selectedCategory).toList();

    final categories = ['All', 'Pain', 'General', 'Respiratory', 'Digestive', 'Sleep', 'Skin', 'Other'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Symptom Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Log Symptom',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddEditSymptomScreen(repository: widget.repository),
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
              builder: (_) => AddEditSymptomScreen(repository: widget.repository),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Symptom'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppColors.primaryContainer,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Symptoms List
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.healing_outlined,
                    title: 'No Symptoms Logged',
                    description: _selectedCategory == 'All'
                        ? 'Start tracking your symptoms to organize your health timeline.'
                        : 'No symptoms in "$_selectedCategory" category.',
                    buttonLabel: 'Log Symptom',
                    onButtonPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddEditSymptomScreen(repository: widget.repository),
                        ),
                      );
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final s = filtered[index];
                      final sevColor = AppColors.getSeverityColor(s.severity);

                      IconData trendIcon = Icons.trending_flat_rounded;
                      Color trendColor = AppColors.info;
                      if (s.trend == 'Improving') {
                        trendIcon = Icons.trending_down_rounded;
                        trendColor = AppColors.success;
                      } else if (s.trend == 'Worsening') {
                        trendIcon = Icons.trending_up_rounded;
                        trendColor = AppColors.danger;
                      }

                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddEditSymptomScreen(
                                repository: widget.repository,
                                existingSymptom: s,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: sevColor.withAlpha(isDark ? 50 : 30),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: sevColor.withAlpha(100)),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          '${s.severity}',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: sevColor,
                                          ),
                                        ),
                                        Text(
                                          '/10',
                                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: sevColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                s.name,
                                                style: AppTypography.titleMedium.copyWith(
                                                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Icon(trendIcon, size: 16, color: trendColor),
                                                const SizedBox(width: 4),
                                                Text(
                                                  s.trend,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: trendColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${s.category} • Started ${DateFormatter.formatDate(s.startDate)} (${s.duration})',
                                          style: AppTypography.bodySmall.copyWith(
                                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (s.trigger.isNotEmpty || s.notes.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                const Divider(),
                                const SizedBox(height: 6),
                                if (s.trigger.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 2.0),
                                    child: Text(
                                      'Context/Trigger: ${s.trigger}',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                if (s.notes.isNotEmpty)
                                  Text(
                                    'Notes: ${s.notes}',
                                    style: AppTypography.bodySmall.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
