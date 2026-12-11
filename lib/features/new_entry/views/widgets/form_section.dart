import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

InputDecoration entryDecoration({
  required bool hasError,
  String? hint,
  Widget? prefix,
}) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  final idle = hasError
      ? border(AppColors.error, 1.5)
      : border(AppColors.border, 1);
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    prefixIcon: prefix,
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    border: idle,
    enabledBorder: idle,
    focusedBorder: border(hasError ? AppColors.error : AppColors.primary, 1.5),
  );
}

class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.label,
    required this.child,
    this.error,
    this.helper,
    this.trailing,
    this.isRequired = true,
    this.highlightLabel = false,
  });

  final String label;
  final Widget child;
  final String? error;
  final String? helper;
  final Widget? trailing;
  final bool isRequired;
  final bool highlightLabel;

  @override
  Widget build(BuildContext context) {
    final labelColor = error != null && highlightLabel
        ? AppColors.error
        : AppColors.textGrey;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isRequired ? '$label *' : label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: labelColor,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
          if (error != null)
            _FieldError(error!)
          else if (helper != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                helper!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.error_outline, size: 14, color: AppColors.error),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class SelectField<T> extends StatelessWidget {
  const SelectField({
    super.key,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
    required this.hint,
    required this.hasError,
  });

  final T? value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;
  final String hint;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      isEmpty: value == null,
      decoration: entryDecoration(
        hasError: hasError,
      ).copyWith(contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          dropdownColor: Colors.white,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textGrey,
          ),
          hint: Text(
            hint,
            style: const TextStyle(fontSize: 15, color: AppColors.textDark),
          ),
          style: const TextStyle(fontSize: 15, color: AppColors.textDark),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(
                  labelOf(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (selected) {
            if (selected != null) onChanged(selected);
          },
        ),
      ),
    );
  }
}
