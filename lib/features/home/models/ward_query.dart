import 'ward_model.dart';

enum WardFilter { all, highPending, lowOutreach }

enum WardSort { pending, outreach, name }

List<WardModel> applyWardQuery(
  List<WardModel> source, {
  required String query,
  required WardFilter filter,
  required WardSort sort,
}) {
  final text = query.trim().toLowerCase();
  final wards = source.where((ward) {
    if (text.isNotEmpty) {
      final matchesName = ward.name.toLowerCase().contains(text);
      final matchesBooth = ward.boothPerformance.any(
        (b) => b.booth.toString().contains(text),
      );
      if (!matchesName && !matchesBooth) return false;
    }
    switch (filter) {
      case WardFilter.all:
        return true;
      case WardFilter.highPending:
        return ward.pending >= 30;
      case WardFilter.lowOutreach:
        return ward.outreach < 60;
    }
  }).toList();

  switch (sort) {
    case WardSort.pending:
      wards.sort((a, b) => b.pending.compareTo(a.pending));
    case WardSort.outreach:
      wards.sort((a, b) => a.outreach.compareTo(b.outreach));
    case WardSort.name:
      wards.sort((a, b) => a.name.compareTo(b.name));
  }
  return wards;
}

String wardSortLabel(WardSort sort) {
  switch (sort) {
    case WardSort.pending:
      return 'Sorted by pending grievances (high → low)';
    case WardSort.outreach:
      return 'Sorted by outreach (low → high)';
    case WardSort.name:
      return 'Sorted by ward name (A → Z)';
  }
}
