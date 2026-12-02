const List<String> _prefixes = <String>['assets/images/', 'assets/tiled/'];

String removeAssetPrefix(String str) {
  for (final String prefix in _prefixes) {
    if (str.startsWith(prefix)) return str.replaceFirst(prefix, '');
  }

  return str;
}
