import 'ward_model.dart';

enum MetricPeriod {
  week('7d', '7D'),
  month('30d', '30D'),
  quarter('90d', '90D');

  const MetricPeriod(this.key, this.label);

  final String key;
  final String label;
}

class OutreachMetrics {
  const OutreachMetrics({
    required this.outreach,
    required this.change,
    required this.contacted,
    required this.target,
    required this.doorToDoor,
    required this.calls,
    required this.events,
  });

  final double outreach;
  final double change;
  final int contacted;
  final int target;
  final int doorToDoor;
  final int calls;
  final int events;

  factory OutreachMetrics.fromMap(Map<String, dynamic> map) => OutreachMetrics(
    outreach: (map['outreach'] as num).toDouble(),
    change: (map['change'] as num).toDouble(),
    contacted: (map['contacted'] as num).toInt(),
    target: (map['target'] as num).toInt(),
    doorToDoor: (map['doorToDoor'] as num).toInt(),
    calls: (map['calls'] as num).toInt(),
    events: (map['events'] as num).toInt(),
  );

  Map<String, dynamic> toMap() => {
    'outreach': outreach,
    'change': change,
    'contacted': contacted,
    'target': target,
    'doorToDoor': doorToDoor,
    'calls': calls,
    'events': events,
  };
}

class ClientModel {
  const ClientModel({
    required this.id,
    required this.order,
    required this.name,
    required this.initials,
    this.photo,
    required this.constituency,
    required this.region,
    required this.district,
    required this.acNumber,
    required this.lokSabha,
    required this.term,
    required this.totalVoters,
    required this.booths,
    required this.wardCount,
    required this.fieldWorkers,
    required this.firstTimeVoters,
    required this.genderMale,
    required this.metrics,
    required this.resolved,
    required this.pending,
    required this.escalated,
    required this.positive,
    required this.neutral,
    required this.negative,
    required this.avgResolutionDays,
    required this.avgResolutionDelta,
    required this.newThisWeek,
    required this.newThisWeekDelta,
    required this.wards,
  });

  final String id;
  final int order;
  final String name;
  final String initials;
  final String? photo;
  final String constituency;
  final String region;
  final String district;
  final int acNumber;
  final String lokSabha;
  final String term;
  final int totalVoters;
  final int booths;
  final int wardCount;
  final int fieldWorkers;
  final int firstTimeVoters;
  final int genderMale;
  final Map<MetricPeriod, OutreachMetrics> metrics;
  final int resolved;
  final int pending;
  final int escalated;
  final int positive;
  final int neutral;
  final int negative;
  final double avgResolutionDays;
  final double avgResolutionDelta;
  final int newThisWeek;
  final int newThisWeekDelta;
  final List<WardModel> wards;

  int get grievanceTotal => resolved + pending;

  int get sentimentTotal => positive + neutral + negative;

  int get resolutionRate =>
      grievanceTotal == 0 ? 0 : (resolved * 100 / grievanceTotal).round();

  int get reach => metrics[MetricPeriod.month]?.outreach.round() ?? 0;

  OutreachMetrics metricsFor(MetricPeriod period) =>
      metrics[period] ?? metrics.values.first;

  factory ClientModel.fromMap(Map<String, dynamic> map) {
    final metricsMap = Map<String, dynamic>.from(map['metrics'] as Map);
    final grievances = Map<String, dynamic>.from(map['grievances'] as Map);
    final sentiment = Map<String, dynamic>.from(map['sentiment'] as Map);
    return ClientModel(
      id: map['id'] as String,
      order: (map['order'] as num?)?.toInt() ?? 0,
      name: map['name'] as String,
      initials: map['initials'] as String,
      photo: map['photo'] as String?,
      constituency: map['constituency'] as String,
      region: map['region'] as String,
      district: map['district'] as String,
      acNumber: (map['acNumber'] as num).toInt(),
      lokSabha: map['lokSabha'] as String,
      term: map['term'] as String,
      totalVoters: (map['totalVoters'] as num).toInt(),
      booths: (map['booths'] as num).toInt(),
      wardCount: (map['wardCount'] as num).toInt(),
      fieldWorkers: (map['fieldWorkers'] as num).toInt(),
      firstTimeVoters: (map['firstTimeVoters'] as num).toInt(),
      genderMale: (map['genderMale'] as num).toInt(),
      metrics: {
        for (final period in MetricPeriod.values)
          if (metricsMap[period.key] != null)
            period: OutreachMetrics.fromMap(
              Map<String, dynamic>.from(metricsMap[period.key] as Map),
            ),
      },
      resolved: (grievances['resolved'] as num).toInt(),
      pending: (grievances['pending'] as num).toInt(),
      escalated: (grievances['escalated'] as num).toInt(),
      positive: (sentiment['positive'] as num).toInt(),
      neutral: (sentiment['neutral'] as num).toInt(),
      negative: (sentiment['negative'] as num).toInt(),
      avgResolutionDays: (map['avgResolutionDays'] as num).toDouble(),
      avgResolutionDelta: (map['avgResolutionDelta'] as num).toDouble(),
      newThisWeek: (map['newThisWeek'] as num).toInt(),
      newThisWeekDelta: (map['newThisWeekDelta'] as num).toInt(),
      wards: (map['wards'] as List)
          .map((e) => WardModel.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'order': order,
    'name': name,
    'initials': initials,
    if (photo != null) 'photo': photo,
    'constituency': constituency,
    'region': region,
    'district': district,
    'acNumber': acNumber,
    'lokSabha': lokSabha,
    'term': term,
    'totalVoters': totalVoters,
    'booths': booths,
    'wardCount': wardCount,
    'fieldWorkers': fieldWorkers,
    'firstTimeVoters': firstTimeVoters,
    'genderMale': genderMale,
    'metrics': {
      for (final entry in metrics.entries) entry.key.key: entry.value.toMap(),
    },
    'grievances': {
      'resolved': resolved,
      'pending': pending,
      'escalated': escalated,
    },
    'sentiment': {
      'positive': positive,
      'neutral': neutral,
      'negative': negative,
    },
    'avgResolutionDays': avgResolutionDays,
    'avgResolutionDelta': avgResolutionDelta,
    'newThisWeek': newThisWeek,
    'newThisWeekDelta': newThisWeekDelta,
    'wards': wards.map((e) => e.toMap()).toList(),
  };
}
