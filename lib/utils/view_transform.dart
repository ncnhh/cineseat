import 'dart:math' as math;
import 'dart:ui';

import 'view_fit.dart';

/// Phép biến đổi world <-> screen (scale + offset), bất biến, thuần Dart.
///
///   screen = world * scale + offset
///   world  = (screen - offset) / scale
class ViewTransform {
  const ViewTransform({required this.scale, required this.offset});

  /// Góc nhìn mặc định: toàn bộ sơ đồ vừa khít viewport, căn giữa.
  factory ViewTransform.fit({
    required Size viewport,
    required Size world,
    double padding = 8,
  }) {
    final fit = ViewFit.contain(
      viewport: viewport,
      world: world,
      padding: padding,
    );
    return ViewTransform(scale: fit.scale, offset: fit.offset);
  }

  final double scale;
  final Offset offset;

  Offset worldToScreen(Offset world) => world * scale + offset;
  Offset screenToWorld(Offset screen) => (screen - offset) / scale;

  /// Vùng world đang nhìn thấy trong viewport (dùng để bỏ qua ghế ngoài màn hình).
  Rect visibleWorldRect(Size viewport) => Rect.fromPoints(
        screenToWorld(Offset.zero),
        screenToWorld(Offset(viewport.width, viewport.height)),
      );

  /// Đổi scale nhưng GIỮ NGUYÊN điểm world đang nằm dưới [focalScreen].
  ///   w = screenToWorld(focal)  ->  offset' = focal - w * newScale
  ViewTransform zoomedAround(Offset focalScreen, double newScale) {
    final w = screenToWorld(focalScreen);
    return ViewTransform(scale: newScale, offset: focalScreen - w * newScale);
  }

  /// Giới hạn offset để sơ đồ không bị kéo hoàn toàn ra khỏi màn hình.
  ///
  /// Mỗi trục, với d = viewport - content:
  ///   offset ∈ [min(0, d) - slack, max(0, d) + slack]
  /// - content lớn hơn viewport (d<0): biên của sơ đồ chỉ được lấn vào trong
  ///   viewport tối đa [slack] px.
  /// - content nhỏ hơn viewport (d>0): sơ đồ chỉ được trượt ra ngoài tối đa [slack] px.
  ViewTransform clampedTo({
    required Size viewport,
    required Size world,
    double slack = 40,
  }) {
    double axis(double off, double content, double view) {
      final d = view - content;
      final lo = math.min(0.0, d) - slack;
      final hi = math.max(0.0, d) + slack;
      return off.clamp(lo, hi).toDouble();
    }

    return ViewTransform(
      scale: scale,
      offset: Offset(
        axis(offset.dx, world.width * scale, viewport.width),
        axis(offset.dy, world.height * scale, viewport.height),
      ),
    );
  }

  static double clampScale(double s, double min, double max) =>
      s.clamp(min, max).toDouble();

  @override
  bool operator ==(Object other) =>
      other is ViewTransform && other.scale == scale && other.offset == offset;

  @override
  int get hashCode => Object.hash(scale, offset);

  @override
  String toString() => 'ViewTransform(scale: $scale, offset: $offset)';
}
