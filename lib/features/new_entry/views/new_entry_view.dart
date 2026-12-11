import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/mobile_number_formatter.dart';
import '../controllers/new_entry_controller.dart';
import 'widgets/choice_groups.dart';
import 'widgets/entry_header.dart';
import 'widgets/form_section.dart';
import 'widgets/notes_field.dart';
import 'widgets/photo_evidence.dart';
import 'widgets/save_success_sheet.dart';

class NewEntryView extends GetView<NewEntryController> {
  const NewEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.goToDashboard();
        },
        child: ColoredBox(
          color: AppColors.surface,
          child: Column(
            children: [
              const EntryAppBar(),
              Obx(
                () => controller.isOnline
                    ? const SizedBox.shrink()
                    : const OfflineBanner(),
              ),
              Expanded(
                child: ListView(
                  controller: controller.scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  children: [
                    Obx(() {
                      final count = controller.submitted.value
                          ? controller.errors.length
                          : 0;
                      return count == 0
                          ? const LocalIdStrip()
                          : AttentionBanner(count: count);
                    }),
                    const _NameField(),
                    const _MobileField(),
                    const _ClientField(),
                    const _WardField(),
                    const _CategoryField(),
                    const _SentimentField(),
                    const _PriorityField(),
                    const PhotoEvidence(),
                    const NotesField(),
                  ],
                ),
              ),
              const _ActionBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class _NameField extends GetView<NewEntryController> {
  const _NameField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.name);
      return FormSection(
        label: 'Citizen Name',
        error: error,
        helper: 'As per Aadhaar / voter ID',
        child: TextField(
          controller: controller.nameController,
          focusNode: controller.nameFocus,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: const TextStyle(fontSize: 15),
          decoration: entryDecoration(
            hasError: error != null,
            hint: 'Full name',
          ),
        ),
      );
    });
  }
}

class _MobileField extends GetView<NewEntryController> {
  const _MobileField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.mobile);
      return FormSection(
        label: 'Mobile Number',
        error: error,
        child: TextField(
          controller: controller.mobileController,
          focusNode: controller.mobileFocus,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [MobileNumberFormatter()],
          style: const TextStyle(fontSize: 15, letterSpacing: 0.3),
          decoration: entryDecoration(
            hasError: error != null,
            hint: '98765 43210',
            prefix: const Padding(
              padding: EdgeInsets.only(left: 16, right: 8),
              child: Text(
                '+91',
                style: TextStyle(fontSize: 15, color: AppColors.textDark),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _ClientField extends GetView<NewEntryController> {
  const _ClientField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.client);
      return FormSection(
        label: 'Client / Constituency',
        error: error,
        helper: 'Pre-selected from your field assignment',
        child: SelectField<String>(
          value: controller.selectedClient?.id,
          items: controller.clients.map((c) => c.id).toList(),
          labelOf: (id) {
            final client = controller.clients.firstWhere((c) => c.id == id);
            return '${client.name} — ${client.constituency}';
          },
          onChanged: controller.selectClient,
          hint: 'Select client',
          hasError: error != null,
        ),
      );
    });
  }
}

class _WardField extends GetView<NewEntryController> {
  const _WardField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.ward);
      final wards = controller.wards;
      return FormSection(
        label: 'Ward',
        error: error,
        helper: 'Wards filtered by selected client',
        child: SelectField<String>(
          value: controller.selectedWard?.id,
          items: wards.map((w) => w.id).toList(),
          labelOf: (id) => wards.firstWhere((w) => w.id == id).name,
          onChanged: controller.selectWard,
          hint: 'Select ward',
          hasError: error != null,
        ),
      );
    });
  }
}

class _CategoryField extends GetView<NewEntryController> {
  const _CategoryField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.category);
      return FormSection(
        label: 'Issue Category',
        error: error,
        highlightLabel: true,
        child: CategoryChips(
          selected: controller.category.value,
          hasError: error != null,
          onSelected: controller.selectCategory,
        ),
      );
    });
  }
}

class _SentimentField extends GetView<NewEntryController> {
  const _SentimentField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final error = controller.errorFor(EntryField.sentiment);
      return FormSection(
        label: 'Citizen Sentiment',
        error: error,
        highlightLabel: true,
        child: SentimentSelector(
          selected: controller.sentiment.value,
          hasError: error != null,
          onSelected: controller.selectSentiment,
        ),
      );
    });
  }
}

class _PriorityField extends GetView<NewEntryController> {
  const _PriorityField();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final suggested = controller.suggestedPriority;
      final hasInput =
          controller.category.value != null ||
          controller.sentiment.value != null;
      return FormSection(
        label: 'Priority',
        isRequired: false,
        trailing: !hasInput
            ? null
            : controller.priorityManual.value
            ? GestureDetector(
                onTap: controller.useSuggestedPriority,
                child: Text(
                  'Use suggested: ${suggested.label}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              )
            : Text(
                '✦ Auto-suggested: ${suggested.label}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.secondary,
                ),
              ),
        child: PrioritySelector(
          selected: controller.priority.value,
          onSelected: controller.selectPriority,
        ),
      );
    });
  }
}

class _ActionBar extends GetView<NewEntryController> {
  const _ActionBar();

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: OutlinedButton(
                  onPressed: controller.isSaving.value ? null : _saveAndNew,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                    shape: shape,
                  ),
                  child: const Text(
                    'Save & New',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: controller.canSaveOffline ? _saveOffline : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.track,
                    disabledForegroundColor: AppColors.textMuted,
                    elevation: 0,
                    shape: shape,
                  ),
                  child: controller.isSaving.value
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.primary,
                          ),
                        )
                      : const Text(
                          'Save Offline',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveAndNew() {
    FocusManager.instance.primaryFocus?.unfocus();
    controller.saveAndNew();
  }

  Future<void> _saveOffline() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await controller.saveOffline();
    if (saved != null) {
      SaveSuccessSheet.show(saved, isOnline: controller.isOnline);
    }
  }
}
