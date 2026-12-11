import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../controllers/new_entry_controller.dart';
import '../../models/grievance_model.dart';

class SaveSuccessSheet extends GetView<NewEntryController> {
  const SaveSuccessSheet({
    super.key,
    required this.grievance,
    required this.isOnline,
  });

  final GrievanceModel grievance;
  final bool isOnline;

  static void show(GrievanceModel grievance, {required bool isOnline}) {
    Get.bottomSheet(
      SaveSuccessSheet(grievance: grievance, isOnline: isOnline),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 34,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Saved on this device',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Grievance for ${grievance.citizenName} is stored locally and queued for sync. No data will be lost if the app closes.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textGrey,
              ),
            ),
            const SizedBox(height: 16),
            _details(),
            const SizedBox(height: 18),
            _actions(),
          ],
        ),
      ),
    );
  }

  Widget _details() {
    final photoCount = grievance.photos.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.storage_outlined,
            label: 'Local ID',
            value: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(grievance.localId, style: _valueStyle),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _copyId,
                  child: const Icon(
                    Icons.copy_outlined,
                    size: 16,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          _DetailRow(
            icon: Icons.schedule,
            label: 'Status',
            value: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule, size: 13, color: AppColors.warning),
                  SizedBox(width: 4),
                  Text(
                    'Pending Sync',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _DetailRow(
            icon: Icons.image_outlined,
            label: 'Photos',
            value: Text(
              photoCount == 0
                  ? 'None attached'
                  : '$photoCount attached · ${Formatters.fileSize(grievance.photoBytes)}',
              style: _valueStyle,
            ),
          ),
          _DetailRow(
            icon: isOnline ? Icons.wifi : Icons.wifi_off,
            label: 'Auto-sync',
            value: Text(
              isOnline ? 'Queued for next sync' : 'When connection returns',
              style: _valueStyle.copyWith(
                color: isOnline ? AppColors.success : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actions() {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: controller.viewSyncQueue,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: shape,
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'View Sync Queue',
                  maxLines: 1,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: controller.addAnother,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: shape,
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Add Another',
                  maxLines: 1,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copyId() async {
    await Clipboard.setData(ClipboardData(text: grievance.localId));
    HapticFeedback.selectionClick();
  }

  static const TextStyle _valueStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textGrey),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
  }
}
