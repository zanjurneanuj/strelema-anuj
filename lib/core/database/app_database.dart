import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String _dbName = 'strelema.db';
  static const int _dbVersion = 5;

  static const String userTable = 'current_user';
  static const String clientCacheTable = 'client_cache';
  static const String grievanceTable = 'grievances';
  static const String draftTable = 'grievance_draft';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $userTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await _createClientCache(db);
    await _createGrievances(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createClientCache(db);
    if (oldVersion < 3) {
      await _createGrievances(db);
    } else if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE $grievanceTable ADD COLUMN sync_error TEXT',
      );
      await db.execute(
        'ALTER TABLE $grievanceTable ADD COLUMN attempts INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (oldVersion < 5) await _createDraft(db);
  }

  Future<void> _createClientCache(Database db) async {
    await db.execute('''
      CREATE TABLE $clientCacheTable (
        id TEXT PRIMARY KEY,
        position INTEGER NOT NULL,
        data TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createGrievances(Database db) async {
    await db.execute('''
      CREATE TABLE $grievanceTable (
        local_id TEXT PRIMARY KEY,
        client_id TEXT NOT NULL,
        client_name TEXT NOT NULL,
        ward_id TEXT NOT NULL,
        ward_name TEXT NOT NULL,
        citizen_name TEXT NOT NULL,
        mobile TEXT NOT NULL,
        category TEXT NOT NULL,
        sentiment TEXT NOT NULL,
        priority TEXT NOT NULL,
        photos TEXT NOT NULL,
        notes TEXT NOT NULL,
        field_worker TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        synced_at TEXT,
        sync_error TEXT,
        attempts INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await _createDraft(db);
  }

  Future<void> _createDraft(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $draftTable (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }
}
