import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../controllers/sync_queue_controller.dart';
import '../../services/grievance_api.dart';

class ConnectionCard extends GetView<SyncQueueController> {
  const ConnectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = controller.isOnline;
      final syncing = controller.isSyncing.value;
      final autoSync = controller.autoSync.value;

      final Color color;
      final Color background;
      final IconData icon;
      final String title;
      final String subtitle;
      if (!online) {
        color = AppColors.warning;
        background = AppColors.warningLight;
        icon = Icons.wifi_off;
        title = 'No internet connection';
        final waiting = controller.queueCount;
        subtitle =
            '$waiting ${waiting == 1 ? 'entry' : 'entries'} waiting to sync';
      } else if (syncing) {
        color = AppColors.info;
        background = AppColors.infoLight;
        icon = Icons.wifi;
        title = 'Online · ${controller.networkLabel}';
        subtitle = 'Sync in progress…';
      } else {
        color = AppColors.success;
        background = AppColors.successLight;
        icon = Icons.wifi;
        title = 'Online · ${controller.networkLabel}';
        final last = controller.lastSyncedAt;
        final synced = last == null
            ? 'Not synced yet'
            : 'Last synced ${Formatters.time(last)}';
        subtitle = '$synced · auto-sync ${autoSync ? 'on' : 'off'}';
      }

      return Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: 'Auto-sync',
              child: Switch(
                value: autoSync,
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.success,
                onChanged: controller.toggleAutoSync,
              ),
            ),
          ],
        ),
      );
    });
  }
}

class SyncProgressCard extends GetView<SyncQueueController> {
  const SyncProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final progress = controller.progress.value;
      return Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.info, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 20,
                  color: AppColors.info,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Syncing ${controller.syncIndex.value} of ${controller.syncTotal.value}…',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.cancelSync,
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: controller.overallProgress,
                  minHeight: 6,
                  color: AppColors.info,
                  backgroundColor: AppColors.infoLight,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _detail(progress),
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
      );
    });
  }

  String _detail(UploadProgress? progress) {
    if (progress == null) return 'Getting ready…';
    final step = progress.isSendingPhotos
        ? 'Uploading photos ${progress.step}/${progress.photoCount}'
        : 'Sending entry';
    return '$step · ${Formatters.fileSize(progress.total)}';
  }
}
