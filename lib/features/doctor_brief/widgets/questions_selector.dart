import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

class QuestionsSelectorWidget extends StatefulWidget {
  final List<String> selectedQuestions;
  final ValueChanged<List<String>> onChanged;

  const QuestionsSelectorWidget({
    super.key,
    required this.selectedQuestions,
    required this.onChanged,
  });

  @override
  State<QuestionsSelectorWidget> createState() => _QuestionsSelectorWidgetState();
}

class _QuestionsSelectorWidgetState extends State<QuestionsSelectorWidget> {
  final TextEditingController _customController = TextEditingController();

  static const List<String> _suggestedClinicalQuestions = [
    'What is the most likely cause of these symptoms?',
    'Are there any diagnostic tests or imaging you recommend?',
    'Are there side effects or drug interactions with my current medicines?',
    'What non-pharmacological or lifestyle modifications would help?',
    'Under what warning signs or red flags should I seek urgent care?',
    'When should we schedule a follow-up review?',
  ];

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _toggleQuestion(String q) {
    final list = List<String>.from(widget.selectedQuestions);
    if (list.contains(q)) {
      list.remove(q);
    } else {
      list.add(q);
    }
    widget.onChanged(list);
  }

  void _addCustomQuestion() {
    final text = _customController.text.trim();
    if (text.isNotEmpty) {
      final list = List<String>.from(widget.selectedQuestions);
      if (!list.contains(text)) {
        list.add(text);
        widget.onChanged(list);
      }
      _customController.clear();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Recommended Questions:',
          style: AppTypography.titleSmall.copyWith(
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 8),
        ..._suggestedClinicalQuestions.map((q) {
          final isSelected = widget.selectedQuestions.contains(q);
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? const Color(0xFF134E4A) : const Color(0xFFCCFBF1))
                  : (isDark ? AppColors.cardDark : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : (isDark ? AppColors.borderDark : AppColors.borderLight),
              ),
            ),
            child: CheckboxListTile(
              dense: true,
              value: isSelected,
              activeColor: AppColors.primary,
              onChanged: (_) => _toggleQuestion(q),
              title: Text(
                q,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          );
        }),
        const SizedBox(height: 12),
        Text(
          'Add Your Own Custom Question:',
          style: AppTypography.titleSmall.copyWith(
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _customController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Can I continue morning jogging?',
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onSubmitted: (_) => _addCustomQuestion(),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _addCustomQuestion,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
              child: const Icon(Icons.add_rounded, size: 20),
            ),
          ],
        ),
        if (widget.selectedQuestions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Included in Doctor Brief (${widget.selectedQuestions.length}):',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.selectedQuestions.map((q) {
              return Chip(
                label: Text(q, style: const TextStyle(fontSize: 11.5)),
                deleteIcon: const Icon(Icons.close, size: 14),
                onDeleted: () => _toggleQuestion(q),
                backgroundColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}
