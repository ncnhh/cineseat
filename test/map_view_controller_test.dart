import 'dart:ui';

import 'package:cineseat/controllers/map_view_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const world = Size(560, 580);
  const portrait = Size(390, 600);
  late MapViewController v;

  setUp(() {
    v = MapViewController(worldSize: world, vsync: const TestVSync());
    v.updateViewport(portrait);
  });
  tearDown(() => v.dispose());

  test('updateViewport lần đầu: đặt góc nhìn mặc định, minScale = scale vừa khít',
      () {
    expect(v.transform, v.defaultTransform);
    expect(v.minScale, v.transform.scale);
    expect(v.maxScale, closeTo(v.minScale * 4.5, 1e-9));
  });

  test('pinch: zoom quanh tiêu điểm giữ nguyên điểm world dưới tiêu điểm', () {
    final focal = portrait.center(Offset.zero);
    final before = v.transform.screenToWorld(focal);
    v.beginGesture(focal);
    v.updateGesture(focalScreen: focal, scale: 2);
    expect(v.transform.scale, closeTo(v.minScale * 2, 1e-9));
    final after = v.transform.screenToWorld(focal);
    expect(after.dx, closeTo(before.dx, 1e-6));
    expect(after.dy, closeTo(before.dy, 1e-6));
  });

  test('scale bị chặn trong [minScale, maxScale]', () {
    v.beginGesture(const Offset(200, 300));
    v.updateGesture(focalScreen: const Offset(200, 300), scale: 1000);
    expect(v.transform.scale, v.maxScale);
    v.updateGesture(focalScreen: const Offset(200, 300), scale: 0.0001);
    expect(v.transform.scale, v.minScale);
  });

  test('pan: kéo rất xa vẫn bị chặn, sơ đồ không ra khỏi màn hình', () {
    v.beginGesture(const Offset(200, 300));
    v.updateGesture(focalScreen: const Offset(200, 300), scale: 3);
    v.updateGesture(focalScreen: const Offset(200 + 9000, 300 + 9000), scale: 3);
    expect(v.transform.offset.dx, v.edgeSlack);
    expect(v.transform.offset.dy, v.edgeSlack);

    v.updateGesture(focalScreen: const Offset(200 - 9000, 300 - 9000), scale: 3);
    final content = world * v.transform.scale;
    expect(v.transform.offset.dx,
        closeTo(portrait.width - content.width - v.edgeSlack, 1e-9));
    expect(v.transform.offset.dy,
        closeTo(portrait.height - content.height - v.edgeSlack, 1e-9));
  });

  test('zoomAt (lăn chuột) giữ điểm world dưới con trỏ', () {
    const cursor = Offset(150, 250);
    final before = v.transform.screenToWorld(cursor);
    v.zoomAt(cursor, 1.5);
    expect(v.transform.scale, closeTo(v.minScale * 1.5, 1e-9));
    // Chỉ kiểm tra nếu clamp không can thiệp (offset nằm trong miền hợp lệ).
    final after = v.transform.screenToWorld(cursor);
    expect((after - before).distance, lessThan(v.edgeSlack / v.transform.scale + 1e-6));
  });

  test('xoay màn hình: giữ mức zoom tương đối, minScale tính lại', () {
    v.zoomAt(portrait.center(Offset.zero), 2.0);
    final ratioBefore = v.transform.scale / v.minScale;
    v.updateViewport(const Size(700, 360)); // ngang
    final ratioAfter = v.transform.scale / v.minScale;
    expect(ratioAfter, closeTo(ratioBefore, 1e-6));
    expect(v.viewport, const Size(700, 360));
  });

  test('cử chỉ khi chưa có viewport không làm gì (không crash)', () {
    final fresh = MapViewController(worldSize: world, vsync: const TestVSync());
    fresh.beginGesture(Offset.zero);
    fresh.updateGesture(focalScreen: const Offset(10, 10), scale: 2);
    fresh.zoomAt(const Offset(5, 5), 2);
    fresh.resetView();
    expect(fresh.viewport.isEmpty, isTrue);
    fresh.dispose();
  });

  testWidgets('resetView đưa về góc nhìn mặc định bằng animation và notify',
      (tester) async {
    final c = MapViewController(worldSize: world, vsync: tester);
    c.updateViewport(portrait);
    final fit = c.defaultTransform;
    var notified = 0;
    c.addListener(() => notified++);

    c.beginGesture(const Offset(100, 100));
    c.updateGesture(focalScreen: const Offset(150, 140), scale: 2.5);
    expect(c.transform, isNot(fit));
    final afterGesture = notified;

    c.resetView();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(c.transform, isNot(fit)); // đang chạy giữa chừng
    await tester.pumpAndSettle();

    expect(c.transform.scale, closeTo(fit.scale, 1e-9));
    expect(c.transform.offset.dx, closeTo(fit.offset.dx, 1e-9));
    expect(c.transform.offset.dy, closeTo(fit.offset.dy, 1e-9));
    expect(notified, greaterThan(afterGesture));
    c.dispose();
  });
}
