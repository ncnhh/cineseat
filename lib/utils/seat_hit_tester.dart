import 'dart:math' as math;
import 'dart:ui';

/// Hit-testing trên TỌA ĐỘ WORLD (đã đổi từ screen bằng ViewTransform).
/// Thuần Dart, không phụ thuộc Widget.
abstract final class SeatHitTester {
  /// Trả về chỉ số ghế được chạm, hoặc null.
  ///
  /// 1) Chạm TRÚNG ô ghế -> ghế đó.
  /// 2) Không trúng nhưng nằm trong [slop] (đơn vị world) quanh một hay nhiều ghế
  ///    -> ghế có TÂM gần nhất (xử lý chạm giữa hai ghế / sát biên).
  /// 3) Còn lại (lối đi, khoảng cách khu, ngoài sơ đồ) -> null.
  static int? hit(List<Rect> rects, Offset world, {double slop = 0}) {
    for (var i = 0; i < rects.length; i++) {
      if (rects[i].contains(world)) return i;
    }
    if (slop <= 0) return null;

    int? best;
    var bestDist = double.infinity;
    for (var i = 0; i < rects.length; i++) {
      final r = rects[i];
      if (!r.inflate(slop).contains(world)) continue;
      final d = (r.center - world).distanceSquared;
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  /// Đổi vùng đệm từ pixel màn hình sang đơn vị world (zoom nhỏ -> world lớn),
  /// có chặn trên để không chạm nhầm sang ghế cách xa.
  static double slopInWorld({
    required double screenPx,
    required double scale,
    required double maxWorld,
  }) =>
      math.min(screenPx / scale, maxWorld);
}
