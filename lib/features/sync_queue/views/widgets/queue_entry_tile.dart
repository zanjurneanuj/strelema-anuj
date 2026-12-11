import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../new_entry/models/grievance_model.dart';

enum EntryState {
  pending(
    'Pending Sync',
    Icons.schedule,
    AppColors.warning,
    AppColors.warningLight,
  ),
  failed('Failed', Icons.error_outline, AppColors.error, AppColors.errorLight),
  syncing('Syncing', Icons.sync, AppColors.info, AppColors.infoLight),
  synced('Synced', Icons.check, AppColors.success, AppColors.successLight);

  const EntryState(this.label, this.icon, this.color, this.background);

  static EntryState of(SyncStatus status) => switch (status) {
    SyncStatus.pending => EntryState.pending,
    SyncStatus.failed => EntryState.failed,
    SyncStatus.synced => EntryState.synced,
  };

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
}

class QueueEntryTile extends StatelessWidget {
  const QueueEntryTile({
    super.key,
    required this.entry,
    required this.constituency,
    required this.isSyncing,
    required this.progress,
    required this.onRetry,
    required this.onOpen,
  });

  final GrievanceModel entry;
  final String constituency;
  final bool isSyncing;
  final double progress;
  final VoidCallback onRetry;
  final VoidCallback onOpen;

  EntryState get _state {
    if (isSyncing) return EntryState.syncing;
    return EntryState.of(entry.status);
  }

  String get _footnote {
    if (isSyncing) {
      return '${entry.localId} · Uploading… ${(progress * 100).round()}%';
    }
    if (entry.status == SyncStatus.failed) {
      return '${entry.localId} · Failed: ${entry.syncError ?? 'unknown error'} · tap to retry';
    }
    return '${entry.localId} · ${Formatters.time(entry.createdAt)}';
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final failed = state == EntryState.failed;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: failed ? AppColors.error : AppColors.border,
            width: failed ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: failed ? onRetry : onOpen,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: state == EntryState.synced || failed
                        ? state.background
                        : AppColors.tile,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.description_outlined,
                    size: 20,
                    color: failed ? AppColors.error : AppColors.textDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: _details(state)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _details(EntryState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                entry.citizenName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(state: state),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${entry.category.label} · ${entry.wardName} · $constituency',
          style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
        ),
        const SizedBox(height: 3),
        Text(
          _footnote,
          style: TextStyle(
            fontSize: 11,
            color: state == EntryState.failed
                ? AppColors.error
                : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.state});

  final EntryState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: state.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(state.icon, size: 13, color: state.color),
          const SizedBox(width: 4),
          Text(
            state.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: state.color,
            ),
          ),
        ],
      ),
    );
  }
}
