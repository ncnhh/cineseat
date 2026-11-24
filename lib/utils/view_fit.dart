import 'dart:math' as math;
import 'dart:ui';

/// Phép biến đổi world -> screen cho "góc nhìn mặc định" (vừa khít viewport).
///
///   screen = world * scale + offset
///   world  = (screen - offset) / scale
///
/// Milestone 4 sẽ mở rộng thành ViewTransform có Pan/Zoom; đây cũng là đích
/// của Reset View.
class ViewFit {
  const ViewFit(this.scale, this.offset);

  final double scale;
  final Offset offset;

  factory ViewFit.contain({
    required Size viewport,
    required Size world,
    double padding = 8,
  }) {
    if (viewport.isEmpty || world.isEmpty) return const ViewFit(1, Offset.zero);
    final availW = math.max(1.0, viewport.width - 2 * padding);
    final availH = math.max(1.0, viewport.height - 2 * padding);
    final scale = math.min(availW / world.width, availH / world.height);
    final offset = Offset(
      (viewport.width - world.width * scale) / 2,
      (viewport.height - world.height * scale) / 2,
    );
    return ViewFit(scale, offset);
  }

  Offset worldToScreen(Offset p) => p * scale + offset;
  Offset screenToWorld(Offset p) => (p - offset) / scale;
}
