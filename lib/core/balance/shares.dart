/// One category's part of a period total.
class CategoryShare {
  const CategoryShare({required this.categoryUid, required this.amount, required this.percent});
  final String categoryUid;
  final int amount;
  final int percent;
}

/// Shares sorted by amount (desc), then uid; percent rounded half up.
List<CategoryShare> sharesOf(Map<String, int> totals) {
  final total = totals.values.fold<int>(0, (a, b) => a + b);
  if (total <= 0) return const [];
  final entries = totals.entries.where((e) => e.value != 0).toList()
    ..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
  return [
    for (final e in entries)
      CategoryShare(categoryUid: e.key, amount: e.value, percent: (e.value * 200 + total) ~/ (2 * total)),
  ];
}
