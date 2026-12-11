import 'dart:convert';

enum GrievanceCategory {
  waterSupply('Water Supply'),
  roads('Roads & Potholes'),
  drainage('Drainage & Sewage'),
  electricity('Street Lights / Power'),
  garbage('Garbage / Sanitation'),
  other('Other');

  const GrievanceCategory(this.label);

  final String label;

  bool get isEssential => this == waterSupply || this == electricity;
}

enum Sentiment {
  positive('Positive'),
  neutral('Neutral'),
  negative('Negative');

  const Sentiment(this.label);

  final String label;
}

enum GrievancePriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const GrievancePriority(this.label);

  final String label;
}

enum SyncStatus { pending, failed, synced }

GrievancePriority suggestPriority(
  GrievanceCategory? category,
  Sentiment? sentiment,
) {
  final base = switch (sentiment) {
    Sentiment.negative => GrievancePriority.high,
    Sentiment.positive => GrievancePriority.low,
    _ => GrievancePriority.medium,
  };
  if (base == GrievancePriority.medium && (category?.isEssential ?? false)) {
    return GrievancePriority.high;
  }
  return base;
}

T? _byName<T extends Enum>(List<T> values, Object? name) =>
    values.where((e) => e.name == name).firstOrNull;

class GrievancePhoto {
  const GrievancePhoto({required this.path, required this.bytes});

  final String path;
  final int bytes;

  factory GrievancePhoto.fromMap(Map<String, dynamic> map) => GrievancePhoto(
    path: map['path'] as String,
    bytes: (map['bytes'] as num).toInt(),
  );

  Map<String, dynamic> toMap() => {'path': path, 'bytes': bytes};
}

class GrievanceModel {
  const GrievanceModel({
    required this.localId,
    required this.clientId,
    required this.clientName,
    required this.wardId,
    required this.wardName,
    required this.citizenName,
    required this.mobile,
    required this.category,
    required this.sentiment,
    required this.priority,
    required this.photos,
    required this.notes,
    required this.fieldWorker,
    required this.status,
    required this.createdAt,
    this.syncedAt,
    this.syncError,
    this.attempts = 0,
  });

  final String localId;
  final String clientId;
  final String clientName;
  final String wardId;
  final String wardName;
  final String citizenName;
  final String mobile;
  final GrievanceCategory category;
  final Sentiment sentiment;
  final GrievancePriority priority;
  final List<GrievancePhoto> photos;
  final String notes;
  final String fieldWorker;
  final SyncStatus status;
  final DateTime createdAt;
  final DateTime? syncedAt;
  final String? syncError;
  final int attempts;

  int get photoBytes => photos.fold(0, (sum, p) => sum + p.bytes);

  static String buildLocalId(String initials, DateTime date, int sequence) =>
      '${localIdPrefix(initials, date)}${sequence.toString().padLeft(4, '0')}';

  static String localIdPrefix(String initials, DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return 'GRV-${initials.toUpperCase()}-$month$day-';
  }

  GrievanceModel copyWith({String? localId}) => GrievanceModel(
    localId: localId ?? this.localId,
    clientId: clientId,
    clientName: clientName,
    wardId: wardId,
    wardName: wardName,
    citizenName: citizenName,
    mobile: mobile,
    category: category,
    sentiment: sentiment,
    priority: priority,
    photos: photos,
    notes: notes,
    fieldWorker: fieldWorker,
    status: status,
    createdAt: createdAt,
    syncedAt: syncedAt,
    syncError: syncError,
    attempts: attempts,
  );

  factory GrievanceModel.fromRow(Map<String, Object?> row) {
    return GrievanceModel(
      localId: row['local_id'] as String,
      clientId: row['client_id'] as String,
      clientName: row['client_name'] as String,
      wardId: row['ward_id'] as String,
      wardName: row['ward_name'] as String,
      citizenName: row['citizen_name'] as String,
      mobile: row['mobile'] as String,
      category:
          _byName(GrievanceCategory.values, row['category']) ??
          GrievanceCategory.other,
      sentiment:
          _byName(Sentiment.values, row['sentiment']) ?? Sentiment.neutral,
      priority:
          _byName(GrievancePriority.values, row['priority']) ??
          GrievancePriority.medium,
      photos: (jsonDecode(row['photos'] as String) as List)
          .map((e) => GrievancePhoto.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      notes: row['notes'] as String,
      fieldWorker: row['field_worker'] as String,
      status: _byName(SyncStatus.values, row['status']) ?? SyncStatus.pending,
      createdAt: DateTime.parse(row['created_at'] as String),
      syncedAt: DateTime.tryParse(row['synced_at'] as String? ?? ''),
      syncError: row['sync_error'] as String?,
      attempts: (row['attempts'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, Object?> toRow() => {
    'local_id': localId,
    'client_id': clientId,
    'client_name': clientName,
    'ward_id': wardId,
    'ward_name': wardName,
    'citizen_name': citizenName,
    'mobile': mobile,
    'category': category.name,
    'sentiment': sentiment.name,
    'priority': priority.name,
    'photos': jsonEncode(photos.map((p) => p.toMap()).toList()),
    'notes': notes,
    'field_worker': fieldWorker,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
    'synced_at': syncedAt?.toIso8601String(),
    'sync_error': syncError,
    'attempts': attempts,
  };
}

class GrievanceDraft {
  const GrievanceDraft({
    required this.localId,
    this.clientId,
    this.wardId,
    required this.citizenName,
    required this.mobile,
    this.category,
    this.sentiment,
    required this.priority,
    required this.priorityManual,
    required this.photos,
    required this.notes,
    required this.savedAt,
  });

  final String localId;
  final String? clientId;
  final String? wardId;
  final String citizenName;
  final String mobile;
  final GrievanceCategory? category;
  final Sentiment? sentiment;
  final GrievancePriority priority;
  final bool priorityManual;
  final List<GrievancePhoto> photos;
  final String notes;
  final DateTime savedAt;

  factory GrievanceDraft.fromMap(Map<String, dynamic> map) {
    return GrievanceDraft(
      localId: map['localId'] as String? ?? '',
      clientId: map['clientId'] as String?,
      wardId: map['wardId'] as String?,
      citizenName: map['citizenName'] as String? ?? '',
      mobile: map['mobile'] as String? ?? '',
      category: _byName(GrievanceCategory.values, map['category']),
      sentiment: _byName(Sentiment.values, map['sentiment']),
      priority:
          _byName(GrievancePriority.values, map['priority']) ??
          GrievancePriority.medium,
      priorityManual: map['priorityManual'] as bool? ?? false,
      photos: (map['photos'] as List? ?? const [])
          .map((e) => GrievancePhoto.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
      notes: map['notes'] as String? ?? '',
      savedAt:
          DateTime.tryParse(map['savedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'localId': localId,
    'clientId': clientId,
    'wardId': wardId,
    'citizenName': citizenName,
    'mobile': mobile,
    'category': category?.name,
    'sentiment': sentiment?.name,
    'priority': priority.name,
    'priorityManual': priorityManual,
    'photos': photos.map((p) => p.toMap()).toList(),
    'notes': notes,
    'savedAt': savedAt.toIso8601String(),
  };
}
