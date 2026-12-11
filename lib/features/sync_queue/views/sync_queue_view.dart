import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../grievances/views/widgets/grievance_record_sheet.dart';
import '../../new_entry/models/grievance_model.dart';
import '../controllers/sync_queue_controller.dart';
import 'widgets/connection_card.dart';
import 'widgets/queue_entry_tile.dart';
import 'widgets/queue_summary.dart';

class SyncQueueView extends GetView<SyncQueueController> {
  const SyncQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.surface,
        child: Column(
          children: [
            const _QueueHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.load,
                color: AppColors.primary,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [
                            const ConnectionCard(),
                            Obx(
                              () => controller.isSyncing.value
                                  ? const SyncProgressCard()
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 12),
                            const QueueStats(),
                            const SizedBox(height: 12),
                            const QueueFilterTabs(),
                          ],
                        ),
                      ),
                    ),
                    const _QueueList(),
                  ],
                ),
              ),
            ),
            const _SyncActionBar(),
          ],
        ),
      ),
    );
  }
}

class _QueueHeader extends GetView<SyncQueueController> {
  const _QueueHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.paddingOf(context).top + 12,
        12,
        16,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sync Queue',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Obx(
                  () => Text(
                    '${controller.entries.length} ${controller.entries.length == 1 ? 'entry' : 'entries'} saved on this device',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.headerMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Obx(() {
            final active = controller.clientFilter.value != null;
            return Material(
              color: active ? AppColors.accent : AppColors.headerChip,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _showClientFilter(context),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    active ? Icons.filter_alt : Icons.filter_alt_outlined,
                    size: 20,
                    color: active ? AppColors.header : Colors.white,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showClientFilter(BuildContext context) {
    Get.bottomSheet(
      SafeArea(
        child: Obx(
          () => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Filter by client',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              _option(null, 'All clients'),
              for (final client in controller.clients)
                _option(client.id, '${client.name} — ${client.constituency}'),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }

  Widget _option(String? id, String label) {
    final selected = controller.clientFilter.value == id;
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.primary : AppColors.textDark,
        ),
      ),
      trailing: selected
          ? const Icon(Icons.check, color: AppColors.primary)
          : null,
      onTap: () => controller.setClientFilter(id),
    );
  }
}

class _QueueList extends GetView<SyncQueueController> {
  const _QueueList();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      final sections = controller.sections;
      if (sections.isEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyQueue(filter: controller.filter.value),
        );
      }

      final rows = <Object>[
        for (final section in sections) ...[section.title, ...section.entries],
      ];
      final syncingId = controller.syncingId.value;
      final progress = controller.progress.value?.fraction ?? 0;

      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            if (row is String) return _SectionLabel(row);
            final entry = row as GrievanceModel;
            return QueueEntryTile(
              entry: entry,
              constituency: controller.constituencyOf(entry),
              isSyncing: entry.localId == syncingId,
              progress: progress,
              onRetry: () => controller.retry(entry),
              onOpen: () => GrievanceRecordSheet.show(
                entry,
                constituency: controller.constituencyOf(entry),
              ),
            );
          },
        ),
      );
    });
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 10),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w600,
          color: AppColors.textGrey,
        ),
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  const _EmptyQueue({required this.filter});

  final QueueFilter filter;

  @override
  Widget build(BuildContext context) {
    final message = switch (filter) {
      QueueFilter.all => 'No grievances saved on this device yet.',
      QueueFilter.pending => 'Nothing waiting to sync.',
      QueueFilter.failed => 'No failed uploads.',
      QueueFilter.synced => 'Nothing has been synced yet.',
    };
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 44,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _SyncActionBar extends GetView<SyncQueueController> {
  const _SyncActionBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(() {
        final online = controller.isOnline;
        final syncing = controller.isSyncing.value;
        final count = controller.queueCount;

        final String label;
        if (syncing) {
          label = 'Syncing… ${(controller.overallProgress * 100).round()}%';
        } else if (!online) {
          label = 'Waiting for connection…';
        } else if (count == 0) {
          label = 'All entries synced';
        } else {
          label = 'Sync Now · $count ${count == 1 ? 'item' : 'items'}';
        }
        final enabled = online && !syncing && count > 0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: enabled ? controller.syncNow : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.track,
                  disabledForegroundColor: AppColors.textMuted,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  online ? Icons.verified_user_outlined : Icons.history,
                  size: 13,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    online
                        ? 'Each entry is sent only once, even if you sync again'
                        : controller.autoSync.value
                        ? 'Sync starts automatically when you reconnect'
                        : 'Turn on auto-sync or tap Sync Now once online',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
