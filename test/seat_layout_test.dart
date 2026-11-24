import 'dart:ui';

import 'package:cineseat/data/mock_seat_data.dart';
import 'package:cineseat/layout/seat_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final seats = MockSeatData.generateSeats();
  final layout = SeatLayout.build(seats);
  const cfg = LayoutConfig();

  test('có đúng 180 Rect, mỗi ghế một Rect và đúng kích thước', () {
    expect(layout.seatRects.length, 180);
    expect(layout.indexById.length, 180);
    for (final r in layout.seatRects) {
      expect(r.width, cfg.seatSize);
      expect(r.height, cfg.seatSize);
    }
  });

  test('không có hai ghế chồng lên nhau', () {
    final rects = layout.seatRects;
    for (var i = 0; i < rects.length; i++) {
      for (var j = i + 1; j < rects.length; j++) {
        expect(rects[i].overlaps(rects[j]), isFalse,
            reason: '${seats[i].id} chồng ${seats[j].id}');
      }
    }
  });

  test('mọi ghế nằm trong world', () {
    final w = layout.worldSize;
    for (final r in layout.seatRects) {
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.top, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(w.width));
      expect(r.bottom, lessThanOrEqualTo(w.height));
    }
  });

  test('cùng hàng thì cùng top, cùng cột thì cùng left', () {
    final tops = <String, double>{};
    final lefts = <int, double>{};
    for (var i = 0; i < seats.length; i++) {
      final r = layout.seatRects[i];
      expect(tops.putIfAbsent(seats[i].rowLabel, () => r.top), r.top);
      expect(lefts.putIfAbsent(seats[i].number, () => r.left), r.left);
    }
  });

  test('lối đi rộng hơn khoảng cách thường', () {
    Rect r(String id) => layout.rectOfId(id)!;
    final normal = r('A02').left - r('A01').right;
    final aisle = r('A09').left - r('A08').right;
    expect(normal, closeTo(cfg.seatGap, 1e-9));
    expect(aisle, closeTo(cfg.seatGap + cfg.aisleWidth, 1e-9));
    expect(layout.aisleStrips.length, 1);
  });

  test('khoảng cách giữa hàng và giữa các khu', () {
    final a = layout.rectOfId('A01')!;
    final b = layout.rectOfId('B01')!;
    final e = layout.rectOfId('E01')!;
    final f = layout.rectOfId('F01')!;
    final j = layout.rectOfId('J01')!;
    final k = layout.rectOfId('K01')!;
    expect(b.top - a.bottom, closeTo(cfg.rowGap, 1e-9));
    expect(f.top - e.bottom, closeTo(cfg.zoneGap, 1e-9));
    expect(k.top - j.bottom, closeTo(cfg.zoneGap, 1e-9));
  });

  test('3 nhãn phân khu và 12 nhãn hàng', () {
    expect(layout.zoneLabels.map((z) => z.text).toList(),
        ['STANDARD', 'VIP', 'COUPLE']);
    expect(layout.rowLabels.length, 12);
    expect(layout.rowLabels.first.text, 'A');
    expect(layout.rowLabels.last.text, 'L');
  });

  test('cặp Couple liền kề cách nhau đúng seatGap (để vẽ liền thành sofa)', () {
    final k1 = layout.rectOfId('K01')!;
    final k2 = layout.rectOfId('K02')!;
    expect(k2.left - k1.right, closeTo(cfg.seatGap, 1e-9));
  });

  test('rectOfId: tồn tại / không tồn tại', () {
    expect(layout.rectOfId('H12'), isNotNull);
    expect(layout.rectOfId('Z99'), isNull);
  });
}

