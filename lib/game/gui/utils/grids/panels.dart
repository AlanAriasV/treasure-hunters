part of '../ui_grids.dart';

/// Grids for boards, papers, inventories, and banners.
abstract final class UiPanelGrids {
  // green board.png & yellow board.png (131x129)
  static const List<SliceRange> _boardCols = <SliceRange>[
    (start: 0, size: 31),
    (start: 33, size: 32),
    (start: 67, size: 31),
  ];
  static const List<SliceRange> _boardRows = <SliceRange>[
    (start: 0, size: 29),
    (start: 31, size: 32),
    (start: 65, size: 29),
  ];
  static const SliceGrid board3x3 = SliceGrid(cols: _boardCols, rows: _boardRows);

  // yellow paper.png (110x108)
  static const List<SliceRange> _paperCols = <SliceRange>[
    (start: 0, size: 19),
    (start: 21, size: 32),
    (start: 55, size: 19),
  ];
  static const List<SliceRange> _paperRows = <SliceRange>[
    (start: 0, size: 17),
    (start: 19, size: 32),
    (start: 53, size: 17),
  ];
  static const SliceGrid paper3x3 = SliceGrid(cols: _paperCols, rows: _paperRows);

  // inventory.png (132x141) - 24x24 uniform slots with 7px H / 9px V outer frame
  static const List<SliceRange> _inventoryCols = <SliceRange>[
    (start: 0, size: 31),
    (start: 33, size: 24),
    (start: 59, size: 31),
  ];
  static const List<SliceRange> _inventoryRows = <SliceRange>[
    (start: 0, size: 33),
    (start: 35, size: 24),
    (start: 61, size: 33),
  ];
  static const SliceGrid inventory3x3 = SliceGrid(cols: _inventoryCols, rows: _inventoryRows);
  static const SliceGrid inventory3x1 = SliceGrid(cols: _inventoryCols, rows: <SliceRange>[(start: 99, size: 42)]);
  static const SliceGrid inventory1x3 = SliceGrid(cols: <SliceRange>[(start: 94, size: 38)], rows: _inventoryRows);
  static const SliceGrid inventory1x1 = SliceGrid(
    cols: <SliceRange>[(start: 94, size: 38)],
    rows: <SliceRange>[(start: 99, size: 42)],
  );

  // small banner.png
  static const SliceGrid smallTopBanner = SliceGrid(
    cols: <SliceRange>[(start: 0, size: 23), (start: 189, size: 32), (start: 25, size: 23)],
    rows: <SliceRange>[(start: 0, size: 17)],
  );
}
