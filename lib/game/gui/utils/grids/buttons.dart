part of '../ui_grids.dart';

/// Grids for `green button.png` and `yellow button.png` (62x62: 4x4 grid of 14x14 tiles, 2px gap).
abstract final class UiButtonGrids {
  static const SliceGrid grid3x1 = SliceGrid(
    cols: <SliceRange>[(start: 16, size: 14), (start: 32, size: 14), (start: 48, size: 14)],
    rows: <SliceRange>[(start: 0, size: 14)],
  );
  static const SliceGrid grid1x1 = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 14)],
    rows: <SliceRange>[(start: 0, size: 14)],
  );
}
