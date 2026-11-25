import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../controllers/map_view_controller.dart';
import '../controllers/seating_controller.dart';
import '../layout/seat_layout.dart';
import '../painters/seat_map_painter.dart';
import '../utils/seat_hit_tester.dart';
import 'seat_map_view.dart';

/// Gắn gesture vào Canvas: kéo (pan), chụm 2 ngón (zoom), chạm (chọn ghế),
/// lăn chuột/trackpad (zoom khi chạy trên desktop/web).
///
/// Widget này chỉ chuyển sự kiện: logic góc nhìn ở [MapViewController],
/// logic ghế ở [SeatingController], hình học ở [SeatLayout].
class InteractiveSeatMap extends StatelessWidget {
  const InteractiveSeatMap({
    super.key,
    required this.painter,
    required this.layout,
    required this.seating,
    required this.view,
  });

  /// Vùng đệm khi chạm (pixel màn hình) để dễ chạm ghế nhỏ.
  static const double hitSlopScreenPx = 6;

  final SeatMapPainter painter;
  final SeatLayout layout;
  final SeatingController seating;
  final MapViewController view;

  void _handleTap(Offset localPosition) {
    final t = view.transform;
    // Screen -> World bằng phép biến đổi nghịch đảo: (screen - offset) / scale
    final world = t.screenToWorld(localPosition);
    final slop = SeatHitTester.slopInWorld(
      screenPx: hitSlopScreenPx,
      scale: t.scale,
      maxWorld: layout.config.seatGap,
    );
    final index = SeatHitTester.hit(layout.seatRects, world, slop: slop);
    if (index != null) seating.toggleSeat(index);
  }

  void _handleSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      view.zoomAt(event.localPosition, math.exp(-event.scrollDelta.dy / 300));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        view.updateViewport(constraints.biggest);
        return Listener(
          onPointerSignal: _handleSignal,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (d) => view.beginGesture(d.localFocalPoint),
            onScaleUpdate: (d) => view.updateGesture(
              focalScreen: d.localFocalPoint,
              scale: d.scale,
            ),
            onTapUp: (d) => _handleTap(d.localPosition),
            child: SeatMapView(painter: painter),
          ),
        );
      },
    );
  }
}
