/// The four OffPath categories in display order, with their labels.
const categoryLabels = {
  'nature': 'Nature',
  'culture': 'Culture',
  'food': 'Food',
  'adventure': 'Adventure',
};

/// Labels for the given category ids, always in display order:
/// ['food', 'nature'] → ['Nature', 'Food'].
List<String> categoryLabelsFor(Iterable<String> ids) => [
  for (final entry in categoryLabels.entries)
    if (ids.contains(entry.key)) entry.value,
];

/// "Nature", "Nature and Food", "Nature, Culture and Food".
String joinWithAnd(List<String> words) {
  if (words.length <= 1) return words.join();
  return '${words.sublist(0, words.length - 1).join(', ')} and ${words.last}';
}