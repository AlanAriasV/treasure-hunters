part of '../ui_grids.dart';

/// Grids for `sliders.png`.
abstract final class UiSliderGrids {
  static const SliceGrid horizontalRail = SliceGrid(
    cols: <SliceRange>[(start: 36, size: 10), (start: 49, size: 10), (start: 62, size: 10)],
    rows: <SliceRange>[(start: 3, size: 6)],
  );
  static const SliceGrid leftButton = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 8)],
    rows: <SliceRange>[(start: 0, size: 12)],
  );
  static const SliceGrid rightButton = SliceGrid(
    cols: <SliceRange>[(start: 16, size: 8)],
    rows: <SliceRange>[(start: 0, size: 12)],
  );
  static const SliceGrid horizontalThumb = SliceGrid(
    cols: <SliceRange>[(start: 27, size: 7)],
    rows: <SliceRange>[(start: 1, size: 11)],
  );
  static const SliceGrid verticalRail = SliceGrid(
    cols: <SliceRange>[(start: 87, size: 6), (start: 99, size: 6), (start: 111, size: 6)],
    rows: <SliceRange>[(start: 0, size: 10), (start: 1, size: 10), (start: 2, size: 10)],
    cells: <List<Rect>>[
      <Rect>[Rect.fromLTWH(87, 0, 6, 10)],
      <Rect>[Rect.fromLTWH(99, 1, 6, 10)],
      <Rect>[Rect.fromLTWH(111, 2, 6, 10)],
    ],
  );
  static const SliceGrid verticalThumb = SliceGrid(
    cols: <SliceRange>[(start: 73, size: 10)],
    rows: <SliceRange>[(start: 2, size: 9)],
  );
}
