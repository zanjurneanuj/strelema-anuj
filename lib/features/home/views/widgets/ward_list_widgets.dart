import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../models/ward_model.dart';
import '../../models/ward_query.dart';

class WardSearchBar extends StatelessWidget {
  const WardSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSortTap,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onSortTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search ward or booth no.',
                hintStyle: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onSortTap,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.filter_alt_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class WardFilterChips extends StatelessWidget {
  const WardFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final WardFilter selected;
  final ValueChanged<WardFilter> onSelected;

  static const _options = [
    (WardFilter.all, 'All wards'),
    (WardFilter.highPending, 'High pending'),
    (WardFilter.lowOutreach, 'Low outreach'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in _options) ...[
            if (option != _options.first) const SizedBox(width: 8),
            _FilterChip(
              label: option.$2,
              selected: selected == option.$1,
              onTap: () => onSelected(option.$1),
            ),
          ],
        ],
      ),
    );
  }
}

class WardSortLine extends StatelessWidget {
  const WardSortLine({super.key, required this.sort});

  final WardSort sort;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.swap_vert, size: 16, color: AppColors.textGrey),
        const SizedBox(width: 4),
        Text(
          wardSortLabel(sort),
          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),
      ],
    );
  }
}

class WardTableHeader extends StatelessWidget {
  const WardTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.tile,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: const Row(
        children: [
          Expanded(child: _HeaderLabel('WARD')),
          SizedBox(width: 96, child: _HeaderLabel('OUTREACH')),
          SizedBox(width: 74, child: _HeaderLabel('PENDING')),
        ],
      ),
    );
  }
}

class ViewAllWardsFooter extends StatelessWidget {
  const ViewAllWardsFooter({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        color: AppColors.tile,
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        child: Text(
          'View all $count wards & booth-level report →',
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class WardEmptyState extends StatelessWidget {
  const WardEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: Text(
          'No wards match your search.',
          style: TextStyle(color: AppColors.textGrey),
        ),
      ),
    );
  }
}

void showWardSortSheet({
  required WardSort Function() current,
  required ValueChanged<WardSort> onSelected,
}) {
  const options = [
    (WardSort.pending, 'Pending grievances (high → low)'),
    (WardSort.outreach, 'Outreach (low → high)'),
    (WardSort.name, 'Ward name (A → Z)'),
  ];
  Get.bottomSheet(
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      child: SafeArea(
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Sort wards by',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              RadioGroup<WardSort>(
                groupValue: current(),
                onChanged: (value) {
                  if (value == null) return;
                  onSelected(value);
                  Get.back();
                },
                child: Column(
                  children: [
                    for (final option in options)
                      RadioListTile<WardSort>(
                        value: option.$1,
                        title: Text(option.$2),
                        activeColor: AppColors.primary,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 1,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 16, color: Colors.white),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WardRow extends StatelessWidget {
  const WardRow({super.key, required this.ward, required this.onTap});

  final WardModel ward;
  final VoidCallback onTap;

  Color get _barColor {
    if (ward.outreach < 55) return AppColors.error;
    if (ward.outreach < 65) return AppColors.warning;
    return AppColors.success;
  }

  (Color, Color) get _pendingColors {
    if (ward.pending >= 40) return (AppColors.errorLight, AppColors.error);
    return (AppColors.warningLight, AppColors.warning);
  }

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeFg) = _pendingColors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ward.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${ward.booths} booths · ${Formatters.indianNumber(ward.voters)} voters',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Outreach',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${ward.outreach}%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ward.outreach / 100,
                      minHeight: 5,
                      color: _barColor,
                      backgroundColor: AppColors.track,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 36,
              padding: const EdgeInsets.symmetric(vertical: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${ward.pending}',
                style: TextStyle(
                  color: badgeFg,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
