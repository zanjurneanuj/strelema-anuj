import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../models/client_model.dart';

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.clients,
    required this.isLive,
    this.updatedAt,
    this.fromBundle = false,
    this.error,
  });

  final List<ClientModel> clients;
  final bool isLive;
  final DateTime? updatedAt;
  final bool fromBundle;
  final String? error;
}

class DashboardException implements Exception {
  const DashboardException(this.message);

  final String message;

  @override
  String toString() => message;
}

class DashboardRepository {
  DashboardRepository(this._appDatabase, {FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final AppDatabase _appDatabase;
  final FirebaseFirestore _firestore;

  static const String _collection = 'clients';
  static const String _seedAsset = 'asset/data/clients.json';

  CollectionReference<Map<String, dynamic>> get _clients =>
      _firestore.collection(_collection);

  Stream<DashboardSnapshot> watchClients() {
    late final StreamController<DashboardSnapshot> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
    var cached = <ClientModel>[];
    var fromBundle = false;
    var seeding = false;

    Future<void> emitFallback([Object? error]) async {
      try {
        if (cached.isEmpty) {
          cached = await _loadBundled();
          fromBundle = true;
        }
        if (controller.isClosed) return;
        controller.add(
          DashboardSnapshot(
            clients: cached,
            isLive: false,
            updatedAt: fromBundle ? null : await _cacheTime(),
            fromBundle: fromBundle,
            error: error == null ? null : _describe(error),
          ),
        );
      } catch (_) {
        if (!controller.isClosed) {
          controller.addError(
            const DashboardException(
              'Could not load dashboard data. Check your connection and try again.',
            ),
          );
        }
      }
    }

    controller = StreamController<DashboardSnapshot>(
      onListen: () async {
        try {
          cached = await _readCache();
        } catch (_) {
          cached = [];
        }
        if (cached.isEmpty) {
          await emitFallback();
        } else if (!controller.isClosed) {
          controller.add(
            DashboardSnapshot(
              clients: cached,
              isLive: false,
              updatedAt: await _cacheTime(),
            ),
          );
        }
        if (controller.isClosed) return;

        subscription = _clients
            .orderBy('order')
            .snapshots(includeMetadataChanges: true)
            .listen((snapshot) async {
              if (snapshot.docs.isEmpty) {
                if (snapshot.metadata.isFromCache) {
                  if (cached.isEmpty) await emitFallback();
                  return;
                }
                if (seeding) return;
                seeding = true;
                try {
                  await _seed();
                } catch (e) {
                  await emitFallback(e);
                }
                return;
              }

              if (!snapshot.metadata.isFromCache &&
                  snapshot.docs.any((doc) => doc.data()['photo'] == null)) {
                _backfillPhotos(snapshot.docs).ignore();
              }

              final clients =
                  snapshot.docs
                      .map(
                        (doc) =>
                            ClientModel.fromMap({...doc.data(), 'id': doc.id}),
                      )
                      .toList()
                    ..sort((a, b) => a.order.compareTo(b.order));
              cached = clients;
              fromBundle = false;
              final now = DateTime.now();
              if (!snapshot.metadata.isFromCache) {
                await _writeCache(clients, now);
              }
              if (controller.isClosed) return;
              controller.add(
                DashboardSnapshot(
                  clients: clients,
                  isLive: !snapshot.metadata.isFromCache,
                  updatedAt: snapshot.metadata.isFromCache
                      ? await _cacheTime() ?? now
                      : now,
                ),
              );
            }, onError: (Object e) => emitFallback(e));
      },
      onCancel: () => subscription?.cancel(),
    );

    return controller.stream;
  }

  String _describe(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'unavailable':
        case 'deadline-exceeded':
          return 'You are offline. Showing saved data.';
        case 'permission-denied':
        case 'unauthenticated':
          return 'Your session cannot read live data. Showing saved data.';
      }
    }
    return 'Could not reach the server. Showing saved data.';
  }

  Future<void> refresh() async {
    final snapshot = await _clients
        .orderBy('order')
        .get(const GetOptions(source: Source.server));
    final clients = snapshot.docs
        .map((doc) => ClientModel.fromMap({...doc.data(), 'id': doc.id}))
        .toList();
    if (clients.isNotEmpty) await _writeCache(clients);
  }

  Future<void> _seed() async {
    final clients = await _loadBundled();
    final batch = _firestore.batch();
    for (final client in clients) {
      batch.set(_clients.doc(client.id), client.toMap());
    }
    await batch.commit();
  }

  Future<void> _backfillPhotos(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final photos = {
      for (final client in await _loadBundled())
        if (client.photo != null) client.id: client.photo!,
    };
    final batch = _firestore.batch();
    var changed = false;
    for (final doc in docs) {
      final photo = photos[doc.id];
      if (doc.data()['photo'] == null && photo != null) {
        batch.update(doc.reference, {'photo': photo});
        changed = true;
      }
    }
    if (changed) await batch.commit();
  }

  Future<List<ClientModel>> _loadBundled() async {
    final raw = await rootBundle.loadString(_seedAsset);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['clients'] as List)
        .map((e) => ClientModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<ClientModel>> _readCache() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.clientCacheTable,
      orderBy: 'position',
    );
    return rows
        .map(
          (row) => ClientModel.fromMap(
            jsonDecode(row['data'] as String) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<DateTime?> _cacheTime() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.clientCacheTable,
      columns: ['updated_at'],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return DateTime.tryParse(rows.first['updated_at'] as String);
  }

  Future<void> _writeCache(List<ClientModel> clients, [DateTime? at]) async {
    final db = await _appDatabase.database;
    final stamp = (at ?? DateTime.now()).toIso8601String();
    await db.transaction((txn) async {
      await txn.delete(AppDatabase.clientCacheTable);
      for (final client in clients) {
        await txn.insert(AppDatabase.clientCacheTable, {
          'id': client.id,
          'position': client.order,
          'data': jsonEncode(client.toMap()),
          'updated_at': stamp,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
