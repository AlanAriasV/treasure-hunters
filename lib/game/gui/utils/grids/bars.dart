part of '../ui_grids.dart';

/// Grids for `life bars/` spritesheets (`big bars.png`, `medium bars.png`, `small bars.png`, `colors.png`).
abstract final class UiBarGrids {
  // big bars.png (128x17)
  static const SliceGrid bigLifeV1 = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 32), (start: 64, size: 32), (start: 96, size: 32)],
    rows: <SliceRange>[(start: 0, size: 17)],
  );
  static const SliceGrid bigLifeV2 = SliceGrid(
    cols: <SliceRange>[(start: 32, size: 32), (start: 64, size: 32), (start: 96, size: 32)],
    rows: <SliceRange>[(start: 0, size: 17)],
  );

  // medium bars.png (104x15)
  static const SliceGrid mediumV1 = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 18), (start: 54, size: 32), (start: 86, size: 18)],
    rows: <SliceRange>[(start: 0, size: 15)],
  );
  static const SliceGrid mediumV2 = SliceGrid(
    cols: <SliceRange>[(start: 18, size: 18), (start: 54, size: 32), (start: 86, size: 18)],
    rows: <SliceRange>[(start: 0, size: 15)],
  );
  static const SliceGrid mediumV3 = SliceGrid(
    cols: <SliceRange>[(start: 36, size: 18), (start: 54, size: 32), (start: 86, size: 18)],
    rows: <SliceRange>[(start: 0, size: 15)],
  );

  // small bars.png (55x7)
  static const SliceGrid smallV1 = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 11), (start: 11, size: 11), (start: 22, size: 11)],
    rows: <SliceRange>[(start: 0, size: 7)],
  );
  static const SliceGrid smallV2 = SliceGrid(
    cols: <SliceRange>[(start: 33, size: 7), (start: 40, size: 8), (start: 48, size: 7)],
    rows: <SliceRange>[(start: 0, size: 7)],
  );
}

/// Grids for `colors.png` (128x2).
abstract final class UiBarColorGrids {
  static const SliceGrid red = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 0), (start: 0, size: 32), (start: 32, size: 0)],
    rows: <SliceRange>[(start: 0, size: 2)],
  );
  static const SliceGrid blue = SliceGrid(
    cols: <SliceRange>[(start: 32, size: 0), (start: 32, size: 32), (start: 64, size: 0)],
    rows: <SliceRange>[(start: 0, size: 1)],
  );
  static const SliceGrid yellow = SliceGrid(
    cols: <SliceRange>[(start: 64, size: 0), (start: 64, size: 32), (start: 96, size: 0)],
    rows: <SliceRange>[(start: 0, size: 1)],
  );
  static const SliceGrid green = SliceGrid(
    cols: <SliceRange>[(start: 96, size: 0), (start: 96, size: 32), (start: 128, size: 0)],
    rows: <SliceRange>[(start: 0, size: 1)],
  );
}
