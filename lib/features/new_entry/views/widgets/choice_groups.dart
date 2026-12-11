import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../models/grievance_model.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.hasError,
    required this.onSelected,
  });

  final GrievanceCategory? selected;
  final bool hasError;
  final ValueChanged<GrievanceCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in GrievanceCategory.values)
          _Pill(
            label: category.label,
            selected: category == selected,
            hasError: hasError,
            onTap: () => onSelected(category),
          ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.hasError,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? AppColors.primary
        : hasError
        ? AppColors.error
        : AppColors.border;
    return Material(
      color: selected ? AppColors.primary : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 16, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Colors.white : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SentimentSelector extends StatelessWidget {
  const SentimentSelector({
    super.key,
    required this.selected,
    required this.hasError,
    required this.onSelected,
  });

  final Sentiment? selected;
  final bool hasError;
  final ValueChanged<Sentiment> onSelected;

  static (IconData, Color) _style(Sentiment sentiment) => switch (sentiment) {
    Sentiment.positive => (Icons.sentiment_satisfied_alt, AppColors.success),
    Sentiment.neutral => (Icons.sentiment_neutral, AppColors.textGrey),
    Sentiment.negative => (Icons.sentiment_dissatisfied, AppColors.error),
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final sentiment in Sentiment.values) ...[
          if (sentiment != Sentiment.values.first) const SizedBox(width: 8),
          Expanded(child: _option(sentiment)),
        ],
      ],
    );
  }

  Widget _option(Sentiment sentiment) {
    final (icon, color) = _style(sentiment);
    final isSelected = sentiment == selected;
    final borderColor = isSelected
        ? color
        : hasError
        ? AppColors.error
        : AppColors.border;
    return Material(
      color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: isSelected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onSelected(sentiment),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  sentiment.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? color : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final GrievancePriority selected;
  final ValueChanged<GrievancePriority> onSelected;

  static Color colorOf(GrievancePriority priority) => switch (priority) {
    GrievancePriority.low => AppColors.success,
    GrievancePriority.medium => AppColors.warning,
    GrievancePriority.high => AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final priority in GrievancePriority.values)
            Expanded(child: _segment(priority)),
        ],
      ),
    );
  }

  Widget _segment(GrievancePriority priority) {
    final isSelected = priority == selected;
    return GestureDetector(
      onTap: () => onSelected(priority),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          priority.label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? colorOf(priority) : AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}
