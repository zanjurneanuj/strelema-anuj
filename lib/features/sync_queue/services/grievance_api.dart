import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../new_entry/models/grievance_model.dart';

class UploadProgress {
  const UploadProgress({
    required this.step,
    required this.photoCount,
    required this.sent,
    required this.total,
  });

  final int step;
  final int photoCount;
  final int sent;
  final int total;

  bool get isSendingPhotos => step <= photoCount;

  double get fraction => total == 0 ? 0 : (sent / total).clamp(0, 1);
}

class DuplicateEntryException implements Exception {
  const DuplicateEntryException(this.localId);

  final String localId;
}

class SyncException implements Exception {
  const SyncException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;
}

class GrievanceApi {
  GrievanceApi(this._idToken, {Dio? dio, String? projectId})
    : _dio =
          dio ?? Dio(_options(projectId ?? Firebase.app().options.projectId));

  final Future<String?> Function() _idToken;
  final Dio _dio;

  static const int _entryBytes = 2048;

  static BaseOptions _options(String projectId) => BaseOptions(
    baseUrl:
        'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/',
    connectTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
  );

  Future<void> upload(
    GrievanceModel grievance, {
    CancelToken? cancelToken,
    void Function(UploadProgress)? onProgress,
  }) async {
    final token = await _idToken();
    final options = Options(
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    );

    final photos = grievance.photos;
    final total =
        photos.fold<int>(0, (sum, p) => sum + p.bytes * 4 ~/ 3) + _entryBytes;
    var done = 0;

    void report(int step, int sent) => onProgress?.call(
      UploadProgress(
        step: step,
        photoCount: photos.length,
        sent: done + sent,
        total: total,
      ),
    );

    for (var i = 0; i < photos.length; i++) {
      final file = File(photos[i].path);
      if (!await file.exists()) continue;
      final encoded = base64Encode(await file.readAsBytes());
      report(i + 1, 0);
      await _create(
        'grievances/${grievance.localId}/photos',
        'photo-${i + 1}',
        {
          'index': _int(i + 1),
          'bytes': _int(photos[i].bytes),
          'image': {'bytesValue': encoded},
        },
        options: options,
        cancelToken: cancelToken,
        onSendProgress: (sent, _) => report(i + 1, sent),
      );
      done += photos[i].bytes * 4 ~/ 3;
    }

    report(photos.length + 1, 0);
    final created = await _create(
      'grievances',
      grievance.localId,
      _fields(grievance),
      options: options,
      cancelToken: cancelToken,
      onSendProgress: (sent, _) => report(photos.length + 1, sent),
    );
    report(photos.length + 1, _entryBytes);
    if (!created) throw DuplicateEntryException(grievance.localId);
  }

  Future<bool> _create(
    String collection,
    String documentId,
    Map<String, Object?> fields, {
    required Options options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      await _dio.post<Object?>(
        collection,
        queryParameters: {'documentId': documentId},
        data: {'fields': fields},
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return true;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      if (e.response?.statusCode == 409) return false;
      throw _describe(e);
    }
  }

  SyncException _describe(DioException e) {
    final code = e.response?.statusCode;
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const SyncException('took too long, check your signal'),
      DioExceptionType.connectionError => const SyncException(
        'no internet connection',
        isOffline: true,
      ),
      DioExceptionType.badResponse when code == 401 || code == 403 =>
        const SyncException('not allowed, please sign in again'),
      DioExceptionType.badResponse => const SyncException('service unavailable, try again later'),
      _ => const SyncException('connection problem'),
    };
  }

  Map<String, Object?> _fields(GrievanceModel g) {
    return {
      'localId': _string(g.localId),
      'clientId': _string(g.clientId),
      'clientName': _string(g.clientName),
      'wardId': _string(g.wardId),
      'wardName': _string(g.wardName),
      'citizenName': _string(g.citizenName),
      'mobile': _string(g.mobile),
      'category': _string(g.category.label),
      'sentiment': _string(g.sentiment.name),
      'priority': _string(g.priority.name),
      'notes': _string(g.notes),
      'fieldWorker': _string(g.fieldWorker),
      'photoCount': _int(g.photos.length),
      'photoBytes': _int(g.photoBytes),
      'createdAt': _time(g.createdAt),
      'uploadedAt': _time(DateTime.now()),
    };
  }

  Map<String, Object?> _string(String value) => {'stringValue': value};

  Map<String, Object?> _int(int value) => {'integerValue': '$value'};

  Map<String, Object?> _time(DateTime value) => {
    'timestampValue': value.toUtc().toIso8601String(),
  };
}
