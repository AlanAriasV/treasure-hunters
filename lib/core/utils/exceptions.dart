class EnumException implements Exception {
  new(String value, {required List<String> allowedValues}) : message = _buildMessage(value, allowedValues);

  final String message;

  static String _buildMessage(String value, List<String> allowedValues) {
    final List<String> names = allowedValues.map((String val) => '"$val"').toList();
    if (names.isEmpty) return 'The value "$value" is not allowed.';
    if (names.length == 1) return 'The value "$value" is not allowed, must be ${names.first}';

    final String last = names.removeLast();
    return 'The value "$value" is not allowed, must be ${names.join(', ')} or $last';
  }

  @override
  String toString() => 'EnumException: $message';
}
