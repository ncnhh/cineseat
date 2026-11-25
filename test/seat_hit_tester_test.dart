import 'dart:ui';

import 'package:cineseat/data/mock_seat_data.dart';
import 'package:cineseat/layout/seat_layout.dart';
import 'package:cineseat/utils/seat_hit_tester.dart';
import 'package:cineseat/utils/view_transform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final seats = MockSeatData.generateSeats();
  final layout = SeatLayout.build(seats);
  final rects = layout.seatRects;
  final gap = layout.config.seatGap;
  int idx(String id) => layout.indexById[id]!;

  // Nhiều góc nhìn khác nhau: mặc định, zoom lớn + pan, zoom vừa, thu nhỏ.
  final transforms = <String, ViewTransform>{
    'fit': ViewTransform.fit(
        viewport: const Size(390, 600), world: layout.worldSize),
    'zoom 2.8 + pan': const ViewTransform(scale: 2.8, offset: Offset(-420, -260)),
    'zoom 1.3 + pan': const ViewTransform(scale: 1.3, offset: Offset(-100, 20)),
    'thu nhỏ 0.5': const ViewTransform(scale: 0.5, offset: Offset(30, 40)),
  };

  test('tâm của cả 180 ghế trúng đúng ghế đó sau mọi Pan/Zoom', () {
    transforms.forEach((name, t) {
      for (var i = 0; i < rects.length; i++) {
        final screen = t.worldToScreen(rects[i].center);
        final world = t.screenToWorld(screen);
        expect(SeatHitTester.hit(rects, world), i, reason: '$name, ${seats[i].id}');
      }
    });
  });

  test('chạm sát góc bên trong ghế (cách biên 1 đơn vị) vẫn trúng', () {
    for (var i = 0; i < rects.length; i++) {
      final r = rects[i];
      expect(SeatHitTester.hit(rects, r.topLeft + const Offset(1, 1)), i);
      expect(SeatHitTester.hit(rects, r.bottomRight - const Offset(1, 1)), i);
    }
  });

  test('ngay ngoài biên 2 đơn vị: slop 0 -> null, có slop -> ghế đó', () {
    final a1 = rects[idx('A01')]; // ghế ngoài cùng bên trái
    final p = Offset(a1.left - 2, a1.center.dy);
    expect(SeatHitTester.hit(rects, p, slop: 0), isNull);
    expect(SeatHitTester.hit(rects, p, slop: gap), idx('A01'));
  });

  test('chạm giữa hai ghế -> ghế có tâm gần hơn', () {
    final a1 = rects[idx('A01')];
    final mid = a1.right + gap / 2;
    expect(SeatHitTester.hit(rects, Offset(mid - 1, a1.center.dy), slop: gap),
        idx('A01'));
    expect(SeatHitTester.hit(rects, Offset(mid + 1, a1.center.dy), slop: gap),
        idx('A02'));
  });

  test('chạm giữa hai hàng -> ghế hàng gần hơn', () {
    final a1 = rects[idx('A01')];
    final b1 = rects[idx('B01')];
    final midY = (a1.bottom + b1.top) / 2;
    expect(SeatHitTester.hit(rects, Offset(a1.center.dx, midY - 1), slop: gap),
        idx('A01'));
    expect(SeatHitTester.hit(rects, Offset(a1.center.dx, midY + 1), slop: gap),
        idx('B01'));
  });

  test('lối đi, khoảng cách giữa khu và ngoài sơ đồ -> null', () {
    final a8 = rects[idx('A08')];
    final a9 = rects[idx('A09')];
    final aisle = Offset((a8.right + a9.left) / 2, a8.center.dy);
    expect(SeatHitTester.hit(rects, aisle, slop: gap), isNull);

    final e1 = rects[idx('E01')];
    final f1 = rects[idx('F01')];
    final zoneGap = Offset(e1.center.dx, (e1.bottom + f1.top) / 2);
    expect(SeatHitTester.hit(rects, zoneGap, slop: gap), isNull);

    expect(SeatHitTester.hit(rects, const Offset(-50, -50), slop: gap), isNull);
    expect(SeatHitTester.hit(rects, const Offset(99999, 99999), slop: gap),
        isNull);
  });

  test('slopInWorld: đổi px màn hình sang world và bị chặn trên', () {
    expect(
        SeatHitTester.slopInWorld(screenPx: 6, scale: 2, maxWorld: 10), 3.0);
    expect(
        SeatHitTester.slopInWorld(screenPx: 6, scale: 0.1, maxWorld: 6), 6.0);
  });
}
