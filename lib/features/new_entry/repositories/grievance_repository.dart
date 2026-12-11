import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../models/grievance_model.dart';

class GrievanceRepository {
  GrievanceRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  static const String _draftId = 'current';

  Future<String> nextLocalId(String initials, DateTime date) async {
    final db = await _appDatabase.database;
    return _nextLocalId(db, initials, date);
  }

  Future<String> _nextLocalId(
    DatabaseExecutor db,
    String initials,
    DateTime date,
  ) async {
    final prefix = GrievanceModel.localIdPrefix(initials, date);
    final rows = await db.query(
      AppDatabase.grievanceTable,
      columns: ['local_id'],
      where: 'local_id LIKE ?',
      whereArgs: ['$prefix%'],
    );
    var last = 0;
    for (final row in rows) {
      final sequence =
          int.tryParse((row['local_id'] as String).substring(prefix.length)) ??
          0;
      if (sequence > last) last = sequence;
    }
    return GrievanceModel.buildLocalId(initials, date, last + 1);
  }

  Future<GrievanceModel> save(GrievanceModel grievance, String initials) async {
    final db = await _appDatabase.database;
    return db.transaction((txn) async {
      var entry = grievance;
      final existing = await txn.query(
        AppDatabase.grievanceTable,
        columns: ['local_id'],
        where: 'local_id = ?',
        whereArgs: [entry.localId],
      );
      if (existing.isNotEmpty) {
        entry = entry.copyWith(
          localId: await _nextLocalId(txn, initials, entry.createdAt),
        );
      }
      await txn.insert(AppDatabase.grievanceTable, entry.toRow());
      return entry;
    });
  }

  Future<int> unsyncedCount() async {
    final db = await _appDatabase.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM ${AppDatabase.grievanceTable} WHERE status != ?',
      [SyncStatus.synced.name],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<GrievanceModel>> all() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.grievanceTable,
      orderBy: 'created_at DESC',
    );
    return rows.map(GrievanceModel.fromRow).toList();
  }

  Future<List<GrievanceModel>> forClient(String clientId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.grievanceTable,
      where: 'client_id = ?',
      whereArgs: [clientId],
      orderBy: 'created_at DESC',
    );
    return rows.map(GrievanceModel.fromRow).toList();
  }

  Future<void> markSynced(String localId, DateTime at) async {
    final db = await _appDatabase.database;
    await db.rawUpdate(
      'UPDATE ${AppDatabase.grievanceTable} '
      'SET status = ?, synced_at = ?, sync_error = NULL, attempts = attempts + 1 '
      'WHERE local_id = ?',
      [SyncStatus.synced.name, at.toIso8601String(), localId],
    );
  }

  Future<void> markFailed(String localId, String error) async {
    final db = await _appDatabase.database;
    await db.rawUpdate(
      'UPDATE ${AppDatabase.grievanceTable} '
      'SET status = ?, sync_error = ?, attempts = attempts + 1 '
      'WHERE local_id = ?',
      [SyncStatus.failed.name, error, localId],
    );
  }

  Future<GrievanceDraft?> loadDraft() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.draftTable,
      where: 'id = ?',
      whereArgs: [_draftId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GrievanceDraft.fromMap(
      jsonDecode(rows.first['data'] as String) as Map<String, dynamic>,
    );
  }

  Future<void> saveDraft(GrievanceDraft draft) async {
    final db = await _appDatabase.database;
    await db.insert(AppDatabase.draftTable, {
      'id': _draftId,
      'data': jsonEncode(draft.toMap()),
      'updated_at': draft.savedAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> clearDraft() async {
    final db = await _appDatabase.database;
    await db.delete(
      AppDatabase.draftTable,
      where: 'id = ?',
      whereArgs: [_draftId],
    );
  }
}
