import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:strelema/features/new_entry/models/grievance_model.dart';
import 'package:strelema/features/sync_queue/services/grievance_api.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, Map<String, Object?> body) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

GrievanceModel _grievance() => GrievanceModel(
  localId: 'GRV-SS-1210-0008',
  clientId: 'siddharth-shirole',
  clientName: 'Siddharth Shirole',
  wardId: 'w1',
  wardName: 'Model Colony',
  citizenName: 'Sunita Ramesh Pawar',
  mobile: '9876543210',
  category: GrievanceCategory.waterSupply,
  sentiment: Sentiment.negative,
  priority: GrievancePriority.high,
  photos: const [],
  notes: '',
  fieldWorker: 'Ajay Kulkarni',
  status: SyncStatus.pending,
  createdAt: DateTime(2026, 12, 10, 10, 41),
);

GrievanceApi _api(_FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'))
    ..httpClientAdapter = adapter;
  return GrievanceApi(() async => 'token', dio: dio, projectId: 'test');
}

void main() {
  test('posts the entry under its local id with the auth token', () async {
    final adapter = _FakeAdapter((_) => _json(200, {}));

    await _api(adapter).upload(_grievance());

    final request = adapter.requests.single;
    expect(request.path, 'grievances');
    expect(request.queryParameters['documentId'], 'GRV-SS-1210-0008');
    expect(request.headers['Authorization'], 'Bearer token');
  });

  test('a 409 from the server is reported as a duplicate', () {
    final adapter = _FakeAdapter((_) => _json(409, {}));

    expect(
      _api(adapter).upload(_grievance()),
      throwsA(isA<DuplicateEntryException>()),
    );
  });

  test('server errors become readable sync failures', () {
    final adapter = _FakeAdapter((_) => _json(403, {}));

    expect(
      _api(adapter).upload(_grievance()),
      throwsA(
        isA<SyncException>().having(
          (e) => e.message,
          'message',
          'not allowed, please sign in again',
        ),
      ),
    );
  });
}
