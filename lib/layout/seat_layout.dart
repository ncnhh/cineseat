import 'dart:ui';

import '../models/seat.dart';
import '../models/seat_type.dart';

/// Thông số bố cục. Đơn vị là "world unit" (không phải pixel màn hình).
class LayoutConfig {
  const LayoutConfig({
    this.seatSize = 26,
    this.seatGap = 6,
    this.aisleWidth = 30,
    this.aisleAfterColumns = const {8},
    this.rowGap = 8,
    this.zoneGap = 36,
    this.zoneHeader = 24,
    this.sideInset = 44,
    this.screenTop = 10,
    this.screenHeight = 38,
    this.screenToHallGap = 34,
    this.bottomInset = 26,
  });

  final double seatSize;
  final double seatGap;
  final double aisleWidth;

  /// Lối đi dọc nằm sau các cột này. Chọn số CHẴN để không cắt đôi cặp Couple.
  final Set<int> aisleAfterColumns;
  final double rowGap;
  final double zoneGap;
  final double zoneHeader;
  final double sideInset;
  final double screenTop;
  final double screenHeight;
  final double screenToHallGap;
  final double bottomInset;
}

class RowLabel {
  const RowLabel(this.text, this.leftBounds, this.rightBounds);
  final String text;
  final Rect leftBounds;
  final Rect rightBounds;
}

class ZoneLabel {
  const ZoneLabel(this.type, this.text, this.bounds);
  final SeatType type;
  final String text;
  final Rect bounds;
}

/// Hình học (world coordinates) của toàn bộ phòng chiếu.
/// Thuần Dart, không phụ thuộc Widget; dùng lại cho hit-testing ở Milestone 4.
class SeatLayout {
  SeatLayout._({
    required this.config,
    required this.worldSize,
    required this.gridLeft,
    required this.gridRight,
    required this.seatRects,
    required this.indexById,
    required this.screenBounds,
    required this.beamBottom,
    required this.rowLabels,
    required this.zoneLabels,
    required this.aisleStrips,
  });

  final LayoutConfig config;
  final Size worldSize;
  final double gridLeft;
  final double gridRight;

  /// Rect của ghế, cùng thứ tự với danh sách Seat đã dùng để build.
  final List<Rect> seatRects;
  final Map<String, int> indexById;

  final Rect screenBounds;
  final double beamBottom;
  final List<RowLabel> rowLabels;
  final List<ZoneLabel> zoneLabels;
  final List<Rect> aisleStrips;

  Rect rectAt(int index) => seatRects[index];

  Rect? rectOfId(String id) {
    final i = indexById[id];
    return i == null ? null : seatRects[i];
  }

  factory SeatLayout.build(
    List<Seat> seats, {
    LayoutConfig config = const LayoutConfig(),
  }) {
    final rowNames = <String>[];
    final rowZone = <SeatType>[];
    final rowIndexByName = <String, int>{};
    var maxCol = 0;
    for (final s in seats) {
      if (!rowIndexByName.containsKey(s.rowLabel)) {
        rowIndexByName[s.rowLabel] = rowNames.length;
        rowNames.add(s.rowLabel);
        rowZone.add(s.type);
      }
      if (s.number > maxCol) maxCol = s.number;
    }

    final pitch = config.seatSize + config.seatGap;
    double xOf(int col) {
      final aislesBefore =
          config.aisleAfterColumns.where((a) => a < col).length;
      return config.sideInset +
          (col - 1) * pitch +
          aislesBefore * config.aisleWidth;
    }

    final gridLeft = config.sideInset;
    final gridRight =
        maxCol > 0 ? xOf(maxCol) + config.seatSize : gridLeft;
    final worldWidth = gridRight + config.sideInset;

    final screenWidth = (gridRight - gridLeft) * 0.82;
    final screenBounds = Rect.fromLTWH(
      worldWidth / 2 - screenWidth / 2,
      config.screenTop,
      screenWidth,
      config.screenHeight,
    );

    var y = screenBounds.bottom + config.screenToHallGap;
    final rowTops = List<double>.filled(rowNames.length, 0);
    final zoneLabels = <ZoneLabel>[];
    for (var r = 0; r < rowNames.length; r++) {
      if (r == 0 || rowZone[r] != rowZone[r - 1]) {
        final gap = r == 0 ? config.zoneHeader : config.zoneGap;
        zoneLabels.add(ZoneLabel(
          rowZone[r],
          rowZone[r].label.toUpperCase(),
          Rect.fromLTWH(gridLeft, y + (gap - 14) / 2, 140, 14),
        ));
        y += gap;
      } else {
        y += config.rowGap;
      }
      rowTops[r] = y;
      y += config.seatSize;
    }

    final rects = List<Rect>.generate(seats.length, (i) {
      final s = seats[i];
      return Rect.fromLTWH(
        xOf(s.number),
        rowTops[rowIndexByName[s.rowLabel]!],
        config.seatSize,
        config.seatSize,
      );
    }, growable: false);

    final rowLabels = <RowLabel>[
      for (var r = 0; r < rowNames.length; r++)
        RowLabel(
          rowNames[r],
          Rect.fromLTWH(gridLeft - 30, rowTops[r], 22, config.seatSize),
          Rect.fromLTWH(gridRight + 8, rowTops[r], 22, config.seatSize),
        ),
    ];

    final aisles = <Rect>[];
    if (rowTops.isNotEmpty) {
      for (final a in config.aisleAfterColumns) {
        if (a < 1 || a >= maxCol) continue;
        aisles.add(Rect.fromLTRB(
          xOf(a) + config.seatSize + 4,
          rowTops.first - 6,
          xOf(a + 1) - 4,
          rowTops.last + config.seatSize + 6,
        ));
      }
    }

    final beamBottom = rowTops.isEmpty
        ? screenBounds.bottom
        : rowTops[rowTops.length > 2 ? 2 : rowTops.length - 1] +
            config.seatSize;

    return SeatLayout._(
      config: config,
      worldSize: Size(worldWidth, y + config.bottomInset),
      gridLeft: gridLeft,
      gridRight: gridRight,
      seatRects: List<Rect>.unmodifiable(rects),
      indexById: Map<String, int>.unmodifiable({
        for (var i = 0; i < seats.length; i++) seats[i].id: i,
      }),
      screenBounds: screenBounds,
      beamBottom: beamBottom,
      rowLabels: List<RowLabel>.unmodifiable(rowLabels),
      zoneLabels: List<ZoneLabel>.unmodifiable(zoneLabels),
      aisleStrips: List<Rect>.unmodifiable(aisles),
    );
  }
}
