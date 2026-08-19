import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/timeline_event_model.dart';
import '../../../data/repositories/health_repository.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/search_bar_widget.dart';

class TimelineScreen extends StatefulWidget {
  final HealthRepository repository;

  const TimelineScreen({super.key, required this.repository});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String _searchQuery = '';
  TimelineEventType? _filterType;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    var events = widget.repository.searchHealthData(_searchQuery);

    if (_filterType != null) {
      events = events.where((e) => e.type == _filterType).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Timeline'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SearchBarWidget(
              hintText: 'Search health timeline events...',
              onChanged: (q) => setState(() => _searchQuery = q),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    label: const Text('All Events'),
                    selected: _filterType == null,
                    onSelected: (_) => setState(() => _filterType = null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.healing, size: 14, color: AppColors.warning),
                    label: const Text('Symptoms'),
                    selected: _filterType == TimelineEventType.symptom,
                    onSelected: (_) => setState(() => _filterType = TimelineEventType.symptom),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.monitor_heart, size: 14, color: AppColors.secondary),
                    label: const Text('Vitals'),
                    selected: _filterType == TimelineEventType.vital,
                    onSelected: (_) => setState(() => _filterType = TimelineEventType.vital),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.medication, size: 14, color: AppColors.accent),
                    label: const Text('Medications'),
                    selected: _filterType == TimelineEventType.medication,
                    onSelected: (_) => setState(() => _filterType = TimelineEventType.medication),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.description, size: 14, color: AppColors.info),
                    label: const Text('Records'),
                    selected: _filterType == TimelineEventType.record,
                    onSelected: (_) => setState(() => _filterType = TimelineEventType.record),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: FilterChip(
                    avatar: const Icon(Icons.event_available, size: 14, color: Color(0xFF8B5CF6)),
                    label: const Text('Consults'),
                    selected: _filterType == TimelineEventType.appointment,
                    onSelected: (_) => setState(() => _filterType = TimelineEventType.appointment),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Events Feed
          Expanded(
            child: events.isEmpty
                ? const EmptyStateView(
                    icon: Icons.timeline_rounded,
                    title: 'No Health Events Found',
                    description: 'Your chronological health activities, symptoms, and records will appear here.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final isLast = index == events.length - 1;

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Timeline Axis & Icon
                            Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: event.color.withAlpha(isDark ? 60 : 30),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: event.color, width: 1.5),
                                  ),
                                  child: Icon(event.icon, size: 16, color: event.color),
                                ),
                                if (!isLast)
                                  Expanded(
                                    child: Container(
                                      width: 2,
                                      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                      margin: const EdgeInsets.symmetric(vertical: 4),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 14),

                            // Event Card
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 16),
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
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: event.color.withAlpha(isDark ? 40 : 20),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            event.typeLabel,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                              color: event.color,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          DateFormatter.formatDateTime(event.timestamp),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      event.title,
                                      style: AppTypography.titleSmall.copyWith(
                                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      event.description,
                                      style: AppTypography.bodySmall.copyWith(
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
