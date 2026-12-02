enum HorizontalDirection {
  left(-1),
  none(0),
  right(1);

  const new(this.value);

  final int value;

  bool get isLeft => this == left;
  bool get isNone => this == none;
  bool get isRight => this == right;

  static HorizontalDirection fromString(String val) => values.firstWhere(
    (HorizontalDirection hd) => hd.name == val,
    orElse: () {
      final List<String> names = values.map((HorizontalDirection hd) => '"${hd.name}"').toList();
      final String last = names.removeLast();
      throw 'The value "$val" is not allowed, must be ${names.join(', ')} or $last';
    },
  );
}
