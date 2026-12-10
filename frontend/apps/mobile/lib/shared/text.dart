const _accents = {
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'á': 'a',
  'ã': 'a',
  'ç': 'c',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'î': 'i',
  'ï': 'i',
  'í': 'i',
  'ô': 'o',
  'ö': 'o',
  'ó': 'o',
  'õ': 'o',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ú': 'u',
  'ÿ': 'y',
  'œ': 'oe',
  'æ': 'ae',
  '’': "'",
};

/// Minuscules sans accents, pour les recherches locales (comme unaccent côté backend).
String foldAccents(String value) {
  final buffer = StringBuffer();
  for (final char in value.toLowerCase().trim().split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}
