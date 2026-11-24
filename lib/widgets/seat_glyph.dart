import 'package:flutter/material.dart';

import '../models/seat_status.dart';
import '../models/seat_type.dart';
import '../painters/seat_renderer.dart';
import '../painters/seat_shape.dart';

/// Ghế thu nhỏ dùng trong Legend. Vẽ bằng đúng SeatRenderer của Canvas.
class SeatGlyph extends StatelessWidget {
  const SeatGlyph({
    super.key,
    required this.type,
    required this.status,
    this.pair = false,
  });

  static const double cell = 26;
  static const double gap = 6;

  final SeatType type;
  final SeatStatus status;

  /// Couple: vẽ cả cặp ghế.
  final bool pair;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: pair ? cell * 2 + gap : cell,
      height: cell,
      child: CustomPaint(painter: _GlyphPainter(type, status, pair)),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.type, this.status, this.pair) {
    const c = SeatGlyph.cell;
    const g = SeatGlyph.gap;
    _shapes = [
      SeatShape.from(const Rect.fromLTWH(0, 0, c, c), type,
          isLeftHalf: true, halfGap: g / 2),
      if (pair)
        SeatShape.from(const Rect.fromLTWH(c + g, 0, c, c), type,
            isLeftHalf: false, halfGap: g / 2),
    ];
  }

  static final SeatRenderer _renderer = SeatRenderer();

  final SeatType type;
  final SeatStatus status;
  final bool pair;
  late final List<SeatShape> _shapes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _shapes) {
      _renderer.draw(canvas, s, type, status);
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter old) =>
      old.type != type || old.status != status || old.pair != pair;
}
