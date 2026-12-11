import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../controllers/new_entry_controller.dart';
import 'form_section.dart';

class NotesField extends GetView<NewEntryController> {
  const NotesField({super.key});

  @override
  Widget build(BuildContext context) {
    return FormSection(
      label: 'Notes',
      isRequired: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            TextField(
              controller: controller.notesController,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: [
                LengthLimitingTextInputFormatter(NewEntryController.notesLimit),
              ],
              style: const TextStyle(fontSize: 15, height: 1.4),
              decoration: const InputDecoration(
                hintText: 'What did the citizen report?',
                hintStyle: TextStyle(color: AppColors.textMuted),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
            const SizedBox(height: 6),
            Obx(
              () => Row(
                children: [
                  _VoiceChip(
                    listening: controller.isListening.value,
                    onTap: controller.toggleVoiceInput,
                  ),
                  const Spacer(),
                  Text(
                    '${controller.notes.value.length} / ${NewEntryController.notesLimit}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceChip extends StatelessWidget {
  const _VoiceChip({required this.listening, required this.onTap});

  final bool listening;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = listening ? AppColors.error : AppColors.textDark;
    return Material(
      color: listening ? AppColors.errorLight : AppColors.tile,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                listening ? Icons.stop_circle_outlined : Icons.mic_none,
                size: 15,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                listening ? 'Listening… tap to stop' : 'Voice to text',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
