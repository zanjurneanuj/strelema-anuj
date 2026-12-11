import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../home/views/widgets/dashboard_card.dart';
import '../../../new_entry/models/grievance_model.dart';
import '../../../sync_queue/views/widgets/queue_entry_tile.dart';
import '../../controllers/grievance_details_controller.dart';
import 'grievance_record_sheet.dart';

class SavedEntriesCard extends GetView<GrievanceDetailsController> {
  const SavedEntriesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Obx(() {
        final entries = controller.savedEntries;
        final visible = controller.visibleEntries;
        final hidden = entries.length - visible.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: CardTitle(
                icon: Icons.assignment_outlined,
                title: 'Saved entries',
                trailing: MutedText('${entries.length} on this device'),
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            if (controller.isLoadingEntries.value)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              )
            else if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: MutedText(
                    'No grievances logged for this client yet.',
                    size: 13,
                  ),
                ),
              )
            else ...[
              for (final entry in visible) ...[
                _EntryRow(
                  entry: entry,
                  onTap: () => GrievanceRecordSheet.show(
                    entry,
                    constituency: controller.constituencyOf(entry),
                  ),
                ),
                if (entry != visible.last)
                  const Divider(height: 1, color: AppColors.border),
              ],
              if (entries.length >
                  GrievanceDetailsController.collapsedEntryCount)
                CardLink(
                  label: hidden > 0
                      ? 'Show all ${entries.length} entries'
                      : 'Show fewer',
                  onTap: controller.toggleShowAllEntries,
                ),
              const SizedBox(height: 12),
            ],
          ],
        );
      }),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.onTap});

  final GrievanceModel entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.citizenName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${entry.category.label} · ${entry.wardName} · ${entry.priority.label} priority',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${entry.localId} · ${GrievanceRecordSheet.savedOn(entry.createdAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(state: EntryState.of(entry.status)),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
