import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'overlay_state.g.dart';

@Riverpod(keepAlive: true)
class OverlayVisible extends _$OverlayVisible {
  @override
  bool build(String overlayKey) => false;

  void open() => state = true;
  void close() => state = false;
}
