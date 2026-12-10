/// Normalizes text for case-insensitive and accent-insensitive search.
String normalizeSearchText(String input) {
  const accents = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ä': 'a',
    'ã': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'ö': 'o',
    'õ': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
  };

  final lower = input.toLowerCase().trim();
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    buf.write(accents[ch] ?? ch);
  }
  return buf.toString();
}

/// Returns true if [query] matches any of [fields] (case/accent-insensitive).
bool matchesNormalizedQuery(String query, List<String> fields) {
  final q = normalizeSearchText(query);
  if (q.isEmpty) return true;
  return fields.any((f) => normalizeSearchText(f).contains(q));
}
