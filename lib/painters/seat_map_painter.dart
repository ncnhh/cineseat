import 'package:flutter/widgets.dart';

import '../controllers/map_view_controller.dart';
import '../controllers/seating_controller.dart';
import '../layout/seat_layout.dart';
import '../models/seat.dart';
import '../models/seat_status.dart';
import '../theme/cinema_palette.dart';
import 'seat_renderer.dart';
import 'seat_shape.dart';

/// Vẽ toàn bộ phòng chiếu (màn hình, lối đi, nhãn, 180 ghế) trên MỘT Canvas.
///
/// - Chỉ ĐỌC: dữ liệu ghế từ [SeatingController], góc nhìn từ [MapViewController],
///   hình học từ [SeatLayout]. Không chứa logic đặt vé.
/// - Tự repaint khi một trong hai controller notify.
/// - Paint/Path/RRect/TextPainter tạo sẵn; ghế nằm ngoài màn hình được bỏ qua.
class SeatMapPainter extends CustomPainter {
  SeatMapPainter({
    required this.layout,
    required this.controller,
    required this.viewController,
    SeatRenderer? renderer,
  })  : assert(controller.seats.length == layout.seatRects.length),
        _renderer = renderer ?? SeatRenderer(),
        _shapes = _buildShapes(layout, controller.seats),
        super(repaint: Listenable.merge([controller, viewController])) {
    _buildDecor();
  }

  final SeatLayout layout;
  final SeatingController controller;
  final MapViewController viewController;
  final SeatRenderer _renderer;
  final List<SeatShape> _shapes;

  int _lastPaintedSeatCount = 0;

  /// Viền nổi bật quanh ghế khớp khi đang tìm theo mã.
  final Paint _highlightPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..isAntiAlias = true
    ..color = CinemaPalette.gold;

  /// Số ghế thực sự được vẽ ở lần paint gần nhất (đã bỏ ghế ngoài màn hình).
  /// Ở góc nhìn mặc định phải bằng 180.
  int get lastPaintedSeatCount => _lastPaintedSeatCount;

  late final Path _screenPath;
  late final Paint _screenPaint;
  late final Paint _screenGlowPaint;
  late final Path _beamPath;
  late final Paint _beamPaint;
  late final Paint _aislePaint;
  late final List<RRect> _aisleRRects;
  late final TextPainter _screenText;
  late final List<TextPainter> _rowTexts;
  late final List<TextPainter> _zoneTexts;
  late final List<Paint> _zoneRulePaints;

  static List<SeatShape> _buildShapes(SeatLayout layout, List<Seat> seats) {
    final halfGap = layout.config.seatGap / 2;
    return List<SeatShape>.generate(
      seats.length,
      (i) => SeatShape.from(
        layout.seatRects[i],
        seats[i].type,
        isLeftHalf: seats[i].number.isOdd,
        halfGap: halfGap,
      ),
      growable: false,
    );
  }

  TextPainter _text(String text, TextStyle style) => TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
      )..layout();

  void _buildDecor() {
    final s = layout.screenBounds;
    const curve = 8.0;
    _screenPath = Path()
      ..moveTo(s.left, s.top + curve)
      ..quadraticBezierTo(s.center.dx, s.top - curve, s.right, s.top + curve)
      ..lineTo(s.right - 6, s.bottom)
      ..quadraticBezierTo(
          s.center.dx, s.bottom - curve * 1.4, s.left + 6, s.bottom)
      ..close();
    _screenPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF6F1E7), Color(0xFF8E93A8)],
      ).createShader(s);
    _screenGlowPaint = Paint()
      ..color = const Color(0x59FFFFFF)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

    _beamPath = Path()
      ..moveTo(s.left + 10, s.bottom)
      ..lineTo(s.right - 10, s.bottom)
      ..lineTo(layout.gridRight, layout.beamBottom)
      ..lineTo(layout.gridLeft, layout.beamBottom)
      ..close();
    _beamPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x26FFFFFF), Color(0x00FFFFFF)],
      ).createShader(
        Rect.fromLTRB(
            layout.gridLeft, s.bottom, layout.gridRight, layout.beamBottom),
      );

    _aislePaint = Paint()..color = const Color(0x0DFFFFFF);
    _aisleRRects = [
      for (final r in layout.aisleStrips)
        RRect.fromRectAndRadius(r, const Radius.circular(6)),
    ];

    _screenText = _text(
      'SCREEN',
      const TextStyle(
        fontSize: 10,
        letterSpacing: 6,
        fontWeight: FontWeight.w700,
        color: Color(0xFF2B2E3B),
      ),
    );

    const rowStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: CinemaPalette.textSecondary,
    );
    _rowTexts = [for (final r in layout.rowLabels) _text(r.text, rowStyle)];

    _zoneTexts = [
      for (final z in layout.zoneLabels)
        _text(
          z.text,
          TextStyle(
            fontSize: 10,
            letterSpacing: 2.5,
            fontWeight: FontWeight.w700,
            color: SeatRenderer.accentOf(z.type),
          ),
        ),
    ];
    _zoneRulePaints = [
      for (final z in layout.zoneLabels)
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = SeatRenderer.accentOf(z.type).withAlpha(60),
    ];
  }

  void dispose() {
    _screenText.dispose();
    for (final t in _rowTexts) {
      t.dispose();
    }
    for (final t in _zoneTexts) {
      t.dispose();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);

    final t = viewController.transform;
    // Vùng world đang nhìn thấy (nới thêm 1 ô để ghế sát mép không bị cắt sớm).
    final visible =
        t.visibleWorldRect(size).inflate(layout.config.seatSize);

    canvas.save();
    canvas.translate(t.offset.dx, t.offset.dy);
    canvas.scale(t.scale);

    _paintScreen(canvas);
    _paintStructure(canvas);
    _paintSeats(canvas, visible);

    canvas.restore();
  }

  void _paintCentered(Canvas canvas, TextPainter tp, Rect bounds) {
    tp.paint(
      canvas,
      Offset(bounds.center.dx - tp.width / 2, bounds.center.dy - tp.height / 2),
    );
  }

  void _paintScreen(Canvas canvas) {
    canvas.drawPath(_beamPath, _beamPaint);
    canvas.drawPath(_screenPath, _screenGlowPaint);
    canvas.drawPath(_screenPath, _screenPaint);
    _paintCentered(canvas, _screenText, layout.screenBounds);
  }

  void _paintStructure(Canvas canvas) {
    for (final r in _aisleRRects) {
      canvas.drawRRect(r, _aislePaint);
    }

    for (var i = 0; i < layout.zoneLabels.length; i++) {
      final b = layout.zoneLabels[i].bounds;
      final tp = _zoneTexts[i];
      final y = b.center.dy;
      tp.paint(canvas, Offset(b.left, y - tp.height / 2));
      canvas.drawLine(
        Offset(b.left + tp.width + 10, y),
        Offset(layout.gridRight, y),
        _zoneRulePaints[i],
      );
    }

    for (var i = 0; i < layout.rowLabels.length; i++) {
      final row = layout.rowLabels[i];
      _paintCentered(canvas, _rowTexts[i], row.leftBounds);
      _paintCentered(canvas, _rowTexts[i], row.rightBounds);
    }
  }

  void _paintSeats(Canvas canvas, Rect visibleWorld) {
    final seats = controller.seats;
    final filtering = controller.isFiltering;
    final highlight = controller.filter.hasQuery;
    var count = 0;
    for (var i = 0; i < seats.length; i++) {
      if (!visibleWorld.overlaps(layout.seatRects[i])) continue;
      final seat = seats[i];
      final matched = !filtering || controller.isMatch(i);
      // Ghế không khớp bị làm mờ; ghế đang chọn mờ nhẹ hơn để vẫn nhận ra.
      final opacity = matched
          ? 1.0
          : (seat.status == SeatStatus.selected ? 0.55 : 0.25);
      _renderer.draw(canvas, _shapes[i], seat.type, seat.status,
          opacity: opacity);
      if (highlight && matched) {
        canvas.drawRRect(_shapes[i].body.inflate(2.5), _highlightPaint);
      }
      count++;
    }
    _lastPaintedSeatCount = count;
  }

  @override
  bool shouldRepaint(covariant SeatMapPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.controller != controller ||
      oldDelegate.viewController != viewController;
}
