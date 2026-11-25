import 'dart:ui';

import 'package:cineseat/utils/view_transform.dart';
import 'package:flutter_test/flutter_test.dart';

void expectOffset(Offset a, Offset b, {double eps = 1e-9}) {
  expect(a.dx, closeTo(b.dx, eps));
  expect(a.dy, closeTo(b.dy, eps));
}

void main() {
  const world = Size(560, 580);
  const viewport = Size(390, 600);

  test('worldToScreen và screenToWorld là nghịch đảo của nhau', () {
    const t = ViewTransform(scale: 2.3, offset: Offset(-120, 45));
    const p = Offset(123.4, 456.7);
    expectOffset(t.screenToWorld(t.worldToScreen(p)), p);
    expectOffset(t.worldToScreen(t.screenToWorld(p)), p);
  });

  test('công thức: world = (screen - offset) / scale', () {
    const t = ViewTransform(scale: 2, offset: Offset(10, 20));
    expectOffset(t.screenToWorld(const Offset(110, 220)), const Offset(50, 100));
    expectOffset(t.worldToScreen(const Offset(50, 100)), const Offset(110, 220));
  });

  test('zoomedAround giữ nguyên điểm world dưới tiêu điểm', () {
    const t = ViewTransform(scale: 0.8, offset: Offset(30, 50));
    const focal = Offset(210, 340);
    final before = t.screenToWorld(focal);
    final z = t.zoomedAround(focal, 2.4);
    expect(z.scale, 2.4);
    expectOffset(z.screenToWorld(focal), before);
    expectOffset(z.worldToScreen(before), focal);
  });

  test('visibleWorldRect khớp với góc viewport', () {
    const t = ViewTransform(scale: 2, offset: Offset(-100, -50));
    final r = t.visibleWorldRect(const Size(400, 600));
    expectOffset(r.topLeft, const Offset(50, 25));
    expectOffset(r.bottomRight, const Offset(250, 325));
  });

  test('fit: sơ đồ vừa khít và nằm trọn trong viewport', () {
    final t = ViewTransform.fit(viewport: viewport, world: world, padding: 0);
    final topLeft = t.worldToScreen(Offset.zero);
    final bottomRight = t.worldToScreen(Offset(world.width, world.height));
    expect(topLeft.dx, greaterThanOrEqualTo(-1e-9));
    expect(topLeft.dy, greaterThanOrEqualTo(-1e-9));
    expect(bottomRight.dx, lessThanOrEqualTo(viewport.width + 1e-9));
    expect(bottomRight.dy, lessThanOrEqualTo(viewport.height + 1e-9));
  });

  group('clampedTo', () {
    test('nội dung lớn hơn viewport: không kéo lố quá slack', () {
      const t = ViewTransform(scale: 3, offset: Offset(5000, 5000));
      final c = t.clampedTo(viewport: viewport, world: world, slack: 40);
      expect(c.offset.dx, 40);
      expect(c.offset.dy, 40);

      const t2 = ViewTransform(scale: 3, offset: Offset(-99999, -99999));
      final c2 = t2.clampedTo(viewport: viewport, world: world, slack: 40);
      expect(c2.offset.dx, viewport.width - world.width * 3 - 40);
      expect(c2.offset.dy, viewport.height - world.height * 3 - 40);
    });

    test('nội dung nhỏ hơn viewport: không bị kéo ra khỏi màn hình', () {
      const t = ViewTransform(scale: 0.5, offset: Offset(-500, 900));
      final c = t.clampedTo(viewport: viewport, world: world, slack: 40);
      expect(c.offset.dx, -40);
      expect(c.offset.dy, viewport.height - world.height * 0.5 + 40);
    });

    test('offset hợp lệ giữ nguyên, scale không đổi', () {
      const t = ViewTransform(scale: 3, offset: Offset(-200, -300));
      final c = t.clampedTo(viewport: viewport, world: world);
      expect(c, t);
    });

    test('luôn còn một phần sơ đồ trong viewport (mọi offset)', () {
      for (final dx in [-1e6, -300.0, 0.0, 300.0, 1e6]) {
        for (final dy in [-1e6, -300.0, 0.0, 300.0, 1e6]) {
          final t = ViewTransform(scale: 1.5, offset: Offset(dx, dy));
          final c = t.clampedTo(viewport: viewport, world: world);
          final rect = Rect.fromLTWH(
            c.offset.dx,
            c.offset.dy,
            world.width * 1.5,
            world.height * 1.5,
          );
          expect(rect.overlaps(Offset.zero & viewport), isTrue,
              reason: 'offset ($dx, $dy)');
        }
      }
    });
  });

  test('clampScale', () {
    expect(ViewTransform.clampScale(0.1, 0.5, 3), 0.5);
    expect(ViewTransform.clampScale(9, 0.5, 3), 3);
    expect(ViewTransform.clampScale(1.2, 0.5, 3), 1.2);
  });
}
