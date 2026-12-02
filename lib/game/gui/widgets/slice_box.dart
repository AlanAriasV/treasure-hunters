import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

typedef SliceRange = ({double start, double size});

class SliceGrid {
  const SliceGrid({required this.cols, required this.rows, this.cells});

  factory SliceGrid.uniform({
    required double tileSize,
    double gap = 0,
    int cols = 3,
    int rows = 3,
    double offsetX = 0,
    double offsetY = 0,
  }) {
    final double step = tileSize + gap;
    return SliceGrid(
      cols: List<SliceRange>.generate(cols, (int i) => (start: offsetX + step * i, size: tileSize)),
      rows: List<SliceRange>.generate(rows, (int i) => (start: offsetY + step * i, size: tileSize)),
    );
  }

  factory SliceGrid.rects(List<List<Rect>> cells) {
    assert(cells.isNotEmpty && cells.length <= 3, 'rows must have 1 to 3 elements');
    assert(cells.first.isNotEmpty && cells.first.length <= 3, 'cols must have 1 to 3 elements');

    return SliceGrid(
      cols: cells.first.map((Rect r) => (start: r.left, size: r.width)).toList(),
      rows: cells.map((List<Rect> row) => (start: row.first.top, size: row.first.height)).toList(),
      cells: cells,
    );
  }

  SliceGrid.single({required double x, required double y, required double width, required double height})
    : cols = <SliceRange>[(start: x, size: width)],
      rows = <SliceRange>[(start: y, size: height)],
      cells = null;

  final List<SliceRange> cols;
  final List<SliceRange> rows;
  final List<List<Rect>>? cells;

  Rect cell(int col, int row) =>
      cells?[row][col] ?? Rect.fromLTWH(cols[col].start, rows[row].start, cols[col].size, rows[row].size);

  double get sourceWidth => cols.fold(0, (double sum, SliceRange r) => sum + r.size);
  double get sourceHeight => rows.fold(0, (double sum, SliceRange r) => sum + r.size);
  Size get sourceSize => Size(sourceWidth, sourceHeight);

  bool get isHorizontallyExpandable => cols.length == 3;
  bool get isVerticallyExpandable => rows.length == 3;
}

class SliceBox extends StatelessWidget {
  const SliceBox({
    required this.image,
    required this.grid,
    this.scale = 2.0,
    this.width,
    this.height,
    this.padding = EdgeInsets.zero,
    this.child,
    super.key,
  });

  final ui.Image image;
  final SliceGrid grid;
  final double scale;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final BoxConstraints constraints = BoxConstraints(
      minWidth: grid.isHorizontallyExpandable
          ? (grid.cols.first.size + grid.cols.last.size) * scale
          : grid.sourceWidth * scale,
      maxWidth: grid.isHorizontallyExpandable ? double.infinity : grid.sourceWidth * scale,
      minHeight: grid.isVerticallyExpandable
          ? (grid.rows.first.size + grid.rows.last.size) * scale
          : grid.sourceHeight * scale,
      maxHeight: grid.isVerticallyExpandable ? double.infinity : grid.sourceHeight * scale,
    );

    return ConstrainedBox(
      constraints: constraints,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SliceBoxPainter(image: image, grid: grid, scale: scale),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

typedef _AxisSegment = ({int index, double dstStart, double dstSize, bool tiled});

class _SliceBoxPainter extends CustomPainter {
  const _SliceBoxPainter({required this.image, required this.grid, required this.scale});

  final ui.Image image;
  final SliceGrid grid;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;

    final List<_AxisSegment> xSegments = _buildSegments(grid.cols, size.width);
    final List<_AxisSegment> ySegments = _buildSegments(grid.rows, size.height);

    for (int pass = 0; pass < 3; pass++) {
      for (final _AxisSegment ySeg in ySegments) {
        for (final _AxisSegment xSeg in xSegments) {
          final int cellPass = switch ((xSeg.tiled, ySeg.tiled)) {
            (true, true) => 0,
            (true, false) || (false, true) => 1,
            (false, false) => 2,
          };
          if (cellPass != pass) continue;

          final Rect src = grid.cell(xSeg.index, ySeg.index);
          final Rect dst = Rect.fromLTWH(xSeg.dstStart, ySeg.dstStart, xSeg.dstSize, ySeg.dstSize);
          if (src.isEmpty || dst.isEmpty) continue;

          if (xSeg.tiled || ySeg.tiled) {
            _drawTiled(canvas, src, dst, paint, bleedX: xSeg.tiled, bleedY: ySeg.tiled);
          } else {
            canvas.drawImageRect(image, src, dst, paint);
          }
        }
      }
    }
  }

  List<_AxisSegment> _buildSegments(List<SliceRange> ranges, double totalSize) => switch (ranges.length) {
    1 => <_AxisSegment>[(index: 0, dstStart: 0, dstSize: totalSize, tiled: false)],
    2 => <_AxisSegment>[
      (index: 0, dstStart: 0, dstSize: ranges[0].size * scale, tiled: false),
      (index: 1, dstStart: totalSize - ranges[1].size * scale, dstSize: ranges[1].size * scale, tiled: false),
    ],
    3 => <_AxisSegment>[
      (index: 0, dstStart: 0, dstSize: ranges[0].size * scale, tiled: false),
      if (totalSize - (ranges[0].size + ranges[2].size) * scale > 0)
        (
          index: 1,
          dstStart: ranges[0].size * scale,
          dstSize: totalSize - (ranges[0].size + ranges[2].size) * scale,
          tiled: true,
        ),
      (index: 2, dstStart: totalSize - ranges[2].size * scale, dstSize: ranges[2].size * scale, tiled: false),
    ],
    _ => const <_AxisSegment>[],
  };

  void _drawTiled(Canvas canvas, Rect src, Rect dst, Paint paint, {required bool bleedX, required bool bleedY}) {
    if (dst.width <= 0 || dst.height <= 0) return;

    final double tileW = src.width * scale;
    final double tileH = src.height * scale;
    final double drawW = tileW + (bleedX ? 0.5 : 0.0);
    final double drawH = tileH + (bleedY ? 0.5 : 0.0);
    final double padX = bleedX ? 0.5 : 1.0;
    final double padY = bleedY ? 0.5 : 1.0;
    final Rect clip = Rect.fromLTRB(dst.left - padX, dst.top - padY, dst.right + padX, dst.bottom + padY);

    canvas.save();
    canvas.clipRect(clip);

    final double startX = bleedX ? dst.left - 0.5 : dst.left;
    final double startY = bleedY ? dst.top - 0.5 : dst.top;
    final double endX = bleedX ? dst.right + 0.5 : dst.right;
    final double endY = bleedY ? dst.bottom + 0.5 : dst.bottom;

    for (double y = startY; y < endY; y += tileH) {
      for (double x = startX; x < endX; x += tileW) {
        canvas.drawImageRect(image, src, Rect.fromLTWH(x, y, drawW, drawH), paint);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_SliceBoxPainter old) => old.image != image || old.grid != grid || old.scale != scale;
}
