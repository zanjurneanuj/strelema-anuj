class IssueCategory {
  const IssueCategory({required this.name, required this.percent});

  final String name;
  final int percent;

  factory IssueCategory.fromMap(Map<String, dynamic> map) => IssueCategory(
    name: map['name'] as String,
    percent: (map['percent'] as num).toInt(),
  );

  Map<String, dynamic> toMap() => {'name': name, 'percent': percent};
}

class BoothPerformance {
  const BoothPerformance({
    required this.booth,
    required this.name,
    required this.reach,
    required this.open,
  });

  final int booth;
  final String name;
  final int reach;
  final int open;

  factory BoothPerformance.fromMap(Map<String, dynamic> map) =>
      BoothPerformance(
        booth: (map['booth'] as num).toInt(),
        name: map['name'] as String,
        reach: (map['reach'] as num).toInt(),
        open: (map['open'] as num).toInt(),
      );

  Map<String, dynamic> toMap() => {
    'booth': booth,
    'name': name,
    'reach': reach,
    'open': open,
  };
}

class WardModel {
  const WardModel({
    required this.id,
    required this.name,
    required this.booths,
    required this.voters,
    required this.outreach,
    required this.pending,
    required this.resolved,
    required this.overdue,
    required this.constituencyAvg,
    required this.categories,
    required this.grievanceTotal,
    required this.boothPerformance,
    required this.sentimentWeeks,
  });

  final String id;
  final String name;
  final int booths;
  final int voters;
  final int outreach;
  final int pending;
  final int resolved;
  final int overdue;
  final int constituencyAvg;
  final List<IssueCategory> categories;
  final int grievanceTotal;
  final List<BoothPerformance> boothPerformance;
  final List<int> sentimentWeeks;

  int get resolutionRate =>
      grievanceTotal == 0 ? 0 : (resolved * 100 / grievanceTotal).round();

  bool get isBelowAverage => outreach < constituencyAvg;

  bool get isImproving =>
      sentimentWeeks.length >= 2 && sentimentWeeks.last >= sentimentWeeks.first;

  factory WardModel.fromMap(Map<String, dynamic> map) => WardModel(
    id: map['id'] as String,
    name: map['name'] as String,
    booths: (map['booths'] as num).toInt(),
    voters: (map['voters'] as num).toInt(),
    outreach: (map['outreach'] as num).toInt(),
    pending: (map['pending'] as num).toInt(),
    resolved: (map['resolved'] as num).toInt(),
    overdue: (map['overdue'] as num).toInt(),
    constituencyAvg: (map['constituencyAvg'] as num).toInt(),
    categories: (map['categories'] as List)
        .map((e) => IssueCategory.fromMap(Map<String, dynamic>.from(e)))
        .toList(),
    grievanceTotal: (map['grievanceTotal'] as num).toInt(),
    boothPerformance: (map['boothPerformance'] as List)
        .map((e) => BoothPerformance.fromMap(Map<String, dynamic>.from(e)))
        .toList(),
    sentimentWeeks: (map['sentimentWeeks'] as List)
        .map((e) => (e as num).toInt())
        .toList(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'booths': booths,
    'voters': voters,
    'outreach': outreach,
    'pending': pending,
    'resolved': resolved,
    'overdue': overdue,
    'constituencyAvg': constituencyAvg,
    'categories': categories.map((e) => e.toMap()).toList(),
    'grievanceTotal': grievanceTotal,
    'boothPerformance': boothPerformance.map((e) => e.toMap()).toList(),
    'sentimentWeeks': sentimentWeeks,
  };
}
