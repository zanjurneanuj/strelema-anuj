import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/mobile_number_formatter.dart';
import '../../../new_entry/models/grievance_model.dart';
import '../../../sync_queue/views/widgets/queue_entry_tile.dart';

class GrievanceRecordSheet extends StatelessWidget {
  const GrievanceRecordSheet({
    super.key,
    required this.entry,
    required this.constituency,
  });

  final GrievanceModel entry;
  final String constituency;

  static void show(GrievanceModel entry, {required String constituency}) {
    Get.bottomSheet(
      GrievanceRecordSheet(entry: entry, constituency: constituency),
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  static String savedOn(DateTime at) =>
      '${Formatters.dayLabel(at)} · ${Formatters.time(at)}';

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      entry.citizenName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(state: EntryState.of(entry.status)),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${entry.localId} · ${savedOn(entry.createdAt)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              _section([
                _Row(
                  'Mobile',
                  '+91 ${MobileNumberFormatter.format(entry.mobile)}',
                ),
                _Row('Client', entry.clientName),
                _Row('Constituency', constituency),
                _Row('Ward', entry.wardName),
                _Row('Category', entry.category.label),
                _Row('Sentiment', entry.sentiment.label),
                _Row('Priority', entry.priority.label),
              ]),
              const SizedBox(height: 12),
              _section([
                _Row(
                  'Field worker',
                  entry.fieldWorker.isEmpty ? '—' : entry.fieldWorker,
                ),
                _Row('Sync', _syncText),
              ]),
              if (entry.photos.isNotEmpty) ...[
                const SizedBox(height: 16),
                _Heading(
                  'Photos · ${entry.photos.length} · ${Formatters.fileSize(entry.photoBytes)}',
                ),
                const SizedBox(height: 8),
                _Photos(photos: entry.photos),
              ],
              const SizedBox(height: 16),
              const _Heading('Notes'),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  entry.notes.isEmpty ? 'No notes added.' : entry.notes,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: entry.notes.isEmpty
                        ? AppColors.textMuted
                        : AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _syncText => switch (entry.status) {
    SyncStatus.synced when entry.syncedAt != null =>
      'Synced ${savedOn(entry.syncedAt!)}',
    SyncStatus.synced => 'Synced',
    SyncStatus.failed => 'Failed: ${entry.syncError ?? 'unknown error'}',
    SyncStatus.pending => 'Waiting to sync',
  };

  Widget _section(List<_Row> rows) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: rows),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textGrey,
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.photos});

  final List<GrievancePhoto> photos;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: i < photos.length
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(photos[i].path),
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: AppColors.tile,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ],
    );
  }
}
