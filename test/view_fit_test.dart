import 'dart:ui';

import 'package:cineseat/utils/view_fit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contain: vừa khít theo chiều hẹp hơn và căn giữa', () {
    final fit = ViewFit.contain(
      viewport: const Size(400, 800),
      world: const Size(500, 600),
      padding: 0,
    );
    expect(fit.scale, closeTo(0.8, 1e-9));
    expect(fit.offset.dx, closeTo(0, 1e-9));
    expect(fit.offset.dy, closeTo(160, 1e-9));
  });

  test('screenToWorld là nghịch đảo của worldToScreen', () {
    final fit = ViewFit.contain(
      viewport: const Size(390, 600),
      world: const Size(560, 580),
    );
    const p = Offset(123.4, 456.7);
    final back = fit.screenToWorld(fit.worldToScreen(p));
    expect(back.dx, closeTo(p.dx, 1e-9));
    expect(back.dy, closeTo(p.dy, 1e-9));
  });

  test('viewport rỗng không sinh NaN/Infinity', () {
    final fit = ViewFit.contain(viewport: Size.zero, world: const Size(10, 10));
    expect(fit.scale.isFinite, isTrue);
    expect(fit.scale, greaterThan(0));
  });
}
