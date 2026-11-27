import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../utils/view_transform.dart';

/// Quản lý góc nhìn (Pan/Zoom) của sơ đồ. Không biết gì về ghế hay đặt vé.
class MapViewController extends ChangeNotifier {
  MapViewController({
    required this.worldSize,
    required TickerProvider vsync,
    this.maxZoomFactor = 4.5,
    this.edgeSlack = 40,
    this.fitPadding = 8,
  }) {
    _animation = AnimationController(vsync: vsync)
      ..addListener(_onAnimationTick);
  }

  final Size worldSize;

  /// scale lớn nhất = scale vừa khít * maxZoomFactor.
  final double maxZoomFactor;
  final double edgeSlack;
  final double fitPadding;

  late final AnimationController _animation;

  ViewTransform _transform =
      const ViewTransform(scale: 1, offset: Offset.zero);
  Size _viewport = Size.zero;
  double _fitScale = 1;

  ViewTransform _gestureStart =
      const ViewTransform(scale: 1, offset: Offset.zero);
  Offset _gestureWorldFocal = Offset.zero;

  ViewTransform _animFrom = const ViewTransform(scale: 1, offset: Offset.zero);
  ViewTransform _animTo = const ViewTransform(scale: 1, offset: Offset.zero);

  ViewTransform get transform => _transform;
  Size get viewport => _viewport;
  double get minScale => _fitScale;
  double get maxScale => _fitScale * maxZoomFactor;

  ViewTransform get defaultTransform => ViewTransform.fit(
        viewport: _viewport,
        world: worldSize,
        padding: fitPadding,
      );

  ViewTransform _clamp(ViewTransform t) => t.clampedTo(
        viewport: _viewport,
        world: worldSize,
        slack: edgeSlack,
      );

  double _clampScale(double s) =>
      ViewTransform.clampScale(s, minScale, maxScale);

  /// Gọi khi kích thước vùng vẽ thay đổi (lần đầu, xoay màn hình...).
  /// KHÔNG notify: được gọi trong lúc layout, và lần paint ngay sau đó sẽ đọc
  /// transform mới. Xoay màn hình giữ điểm đang ở giữa và mức zoom tương đối.
  void updateViewport(Size size) {
    if (size.isEmpty || size == _viewport) return;
    final fit = ViewTransform.fit(
      viewport: size,
      world: worldSize,
      padding: fitPadding,
    );
    if (_viewport.isEmpty) {
      _viewport = size;
      _fitScale = fit.scale;
      _transform = fit;
      return;
    }
    final centerWorld = _transform.screenToWorld(_viewport.center(Offset.zero));
    final zoomRatio = _transform.scale / _fitScale;
    _animation.stop();
    _viewport = size;
    _fitScale = fit.scale;
    final s = _clampScale(fit.scale * zoomRatio);
    _transform = _clamp(ViewTransform(
      scale: s,
      offset: size.center(Offset.zero) - centerWorld * s,
    ));
  }

  // ---- Gesture: một ngón = pan, hai ngón = pan + zoom quanh tâm hai ngón ----

  void beginGesture(Offset focalScreen) {
    if (_viewport.isEmpty) return;
    _animation.stop();
    _gestureStart = _transform;
    _gestureWorldFocal = _transform.screenToWorld(focalScreen);
  }

  /// [scale] là hệ số tích lũy từ lúc beginGesture (đúng như ScaleUpdateDetails.scale).
  /// Điểm world ban đầu dưới tiêu điểm luôn được giữ dưới tiêu điểm hiện tại,
  /// nên pan và zoom hoạt động đồng thời, đúng tâm hai ngón.
  void updateGesture({required Offset focalScreen, required double scale}) {
    if (_viewport.isEmpty) return;
    final s = _clampScale(_gestureStart.scale * scale);
    _setTransform(_clamp(ViewTransform(
      scale: s,
      offset: focalScreen - _gestureWorldFocal * s,
    )));
  }

  /// Zoom theo hệ số quanh một điểm (lăn chuột / trackpad).
  void zoomAt(Offset focalScreen, double factor) {
    if (_viewport.isEmpty) return;
    _animation.stop();
    final s = _clampScale(_transform.scale * factor);
    _setTransform(_clamp(_transform.zoomedAround(focalScreen, s)));
  }

  // ---- Animation ----

  void animateTo(
    ViewTransform target, {
    Duration duration = const Duration(milliseconds: 380),
  }) {
    if (_viewport.isEmpty) return;
    _animFrom = _transform;
    _animTo = _clamp(target);
    _animation
      ..duration = duration
      ..forward(from: 0);
  }

  /// Đưa [worldRect] vào giữa khung nhìn bằng animation. Chỉ phóng to thêm nếu
  /// đang nhìn quá xa; không bao giờ thu nhỏ lại. Không đụng tới ghế đã chọn.
  void focusOn(Rect worldRect, {double zoomFactor = 2.5}) {
    if (_viewport.isEmpty) return;
    final s = _clampScale(math.max(_transform.scale, _fitScale * zoomFactor));
    animateTo(ViewTransform(
      scale: s,
      offset: _viewport.center(Offset.zero) - worldRect.center * s,
    ));
  }

  /// Đưa cả [worldRect] vào khung nhìn (có đệm), không phóng quá [maxZoomFactor]
  /// lần mức vừa khít. Dùng khi tìm kiếm: một ghế thì phóng vừa phải, cả hàng
  /// thì thu về cho vừa hàng.
  void showRect(Rect worldRect, {double padding = 32, double maxZoomFactor = 3}) {
    if (_viewport.isEmpty || worldRect.isEmpty) return;
    final fitW = math.max(1.0, _viewport.width - 2 * padding) / worldRect.width;
    final fitH =
        math.max(1.0, _viewport.height - 2 * padding) / worldRect.height;
    final s = _clampScale(math.min(math.min(fitW, fitH), _fitScale * maxZoomFactor));
    animateTo(ViewTransform(
      scale: s,
      offset: _viewport.center(Offset.zero) - worldRect.center * s,
    ));
  }

  /// Chỉ đặt lại góc nhìn; không đụng tới ghế đã chọn hay bộ lọc.
  void resetView() => animateTo(defaultTransform);

  void _onAnimationTick() {
    final t = Curves.easeInOutCubic.transform(_animation.value);
    _setTransform(ViewTransform(
      scale: lerpDouble(_animFrom.scale, _animTo.scale, t)!,
      offset: Offset.lerp(_animFrom.offset, _animTo.offset, t)!,
    ));
  }

  void _setTransform(ViewTransform t) {
    if (t == _transform) return;
    _transform = t;
    notifyListeners();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }
}
