import 'package:flutter/material.dart';

import '../models/seat_status.dart';
import '../models/seat_type.dart';
import '../theme/cinema_palette.dart';
import 'seat_shape.dart';

class _SeatStyle {
  const _SeatStyle({
    required this.fill,
    required this.back,
    required this.border,
    required this.borderWidth,
    required this.mark,
    this.glow,
  });

  final Color fill;
  final Color back;
  final Color border;
  final double borderWidth;
  final Color mark;
  final Color? glow;
}

/// Vẽ MỘT ghế theo (loại, trạng thái). Dùng chung cho Canvas và Legend để
/// hai nơi luôn giống nhau. Toàn bộ màu/Paint được tạo một lần.
///
/// Phân biệt trạng thái không chỉ bằng màu:
///  - Available: viền + lưng ghế màu accent của loại ghế
///  - Selected : đặc, viền trắng dày, phát sáng, dấu tick
///  - Booked   : xám tối, dấu X
///  - Locked   : viền đỏ, dấu gạch chéo
class SeatRenderer {
  SeatRenderer()
      : _styles = List<_SeatStyle>.generate(
          SeatType.values.length * SeatStatus.values.length,
          (i) => _styleFor(
            SeatType.values[i ~/ SeatStatus.values.length],
            SeatStatus.values[i % SeatStatus.values.length],
          ),
          growable: false,
        );

  static const Color _base = Color(0xFF1B1E2A);
  static const Color _white = Color(0xFFFFFFFF);

  static Color accentOf(SeatType type) => switch (type) {
        SeatType.standard => CinemaPalette.standardAccent,
        SeatType.vip => CinemaPalette.vipAccent,
        SeatType.couple => CinemaPalette.coupleAccent,
      };

  static _SeatStyle _styleFor(SeatType type, SeatStatus status) {
    final accent = accentOf(type);
    switch (status) {
      case SeatStatus.available:
        return _SeatStyle(
          fill: Color.lerp(_base, accent, 0.14)!,
          back: Color.lerp(_base, accent, 0.72)!,
          border: Color.lerp(_base, accent, 0.9)!,
          borderWidth: 1.1,
          mark: accent,
        );
      case SeatStatus.selected:
        return _SeatStyle(
          fill: accent,
          back: Color.lerp(accent, _white, 0.4)!,
          border: _white,
          borderWidth: 1.8,
          mark: const Color(0xFF14151E),
          glow: accent,
        );
      case SeatStatus.booked:
        return const _SeatStyle(
          fill: Color(0xFF262A35),
          back: Color(0xFF303542),
          border: Color(0xFF303542),
          borderWidth: 1,
          mark: Color(0xFF5A6072),
        );
      case SeatStatus.locked:
        return const _SeatStyle(
          fill: Color(0xFF1A1315),
          back: Color(0xFF2A1C1E),
          border: CinemaPalette.lockedBorder,
          borderWidth: 1.2,
          mark: CinemaPalette.lockedBorder,
        );
    }
  }

  final List<_SeatStyle> _styles;

  final Paint _fill = Paint()
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;
  final Paint _markPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;
  final Paint _glowPaint = Paint()
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

  Color _tone(Color c, double opacity) =>
      opacity >= 1.0 ? c : c.withAlpha((255 * opacity).round());

  /// [opacity] < 1 dùng cho ghế bị làm mờ khi lọc (Milestone 5).
  void draw(
    Canvas canvas,
    SeatShape shape,
    SeatType type,
    SeatStatus status, {
    double opacity = 1.0,
  }) {
    final style = _styles[type.index * SeatStatus.values.length + status.index];

    final glow = style.glow;
    if (glow != null) {
      _glowPaint.color = glow.withAlpha((112 * opacity).round());
      canvas.drawRRect(shape.body.inflate(1.5), _glowPaint);
    }

    _fill.color = _tone(style.back, opacity);
    final armL = shape.armLeft;
    final armR = shape.armRight;
    if (armL != null) canvas.drawRRect(armL, _fill);
    if (armR != null) canvas.drawRRect(armR, _fill);
    canvas.drawRRect(shape.back, _fill);

    _fill.color = _tone(style.fill, opacity);
    canvas.drawRRect(shape.body, _fill);

    _stroke
      ..color = _tone(style.border, opacity)
      ..strokeWidth = style.borderWidth;
    canvas.drawRRect(shape.body, _stroke);

    _drawMark(canvas, shape, status, style, opacity);
  }

  void _drawMark(Canvas canvas, SeatShape shape, SeatStatus status,
      _SeatStyle style, double opacity) {
    if (status == SeatStatus.available) return;
    _markPaint.color = _tone(style.mark, opacity);
    final c = shape.markCenter;
    final r = shape.markRadius;

    switch (status) {
      case SeatStatus.selected: // dấu tick
        final mid = Offset(c.dx - r * 0.25, c.dy + r * 0.75);
        canvas.drawLine(Offset(c.dx - r, c.dy), mid, _markPaint);
        canvas.drawLine(mid, Offset(c.dx + r, c.dy - r * 0.7), _markPaint);
      case SeatStatus.booked: // dấu X
        final k = r * 0.7;
        canvas.drawLine(
            Offset(c.dx - k, c.dy - k), Offset(c.dx + k, c.dy + k), _markPaint);
        canvas.drawLine(
            Offset(c.dx - k, c.dy + k), Offset(c.dx + k, c.dy - k), _markPaint);
      case SeatStatus.locked: // gạch chéo
        canvas.drawLine(Offset(c.dx - r, c.dy + r * 0.9),
            Offset(c.dx + r, c.dy - r * 0.9), _markPaint);
      case SeatStatus.available:
        break;
    }
  }
}
