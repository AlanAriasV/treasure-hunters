void requireNonNegative(num value, [String? name, String? message]) {
  if (value < 0) {
    throw ArgumentError.value(value, name, message ?? 'Negative values are not allowed');
  }
}
