import 'package:cineseat/main.dart';
import 'package:cineseat/models/seat.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:cineseat/widgets/interactive_seat_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kiểm tra đường đi đầy đủ: tap (toạ độ màn hình) -> ViewTransform -> hit-test
/// -> SeatingController, ở nhiều mức Pan/Zoom, cho CẢ 180 ghế.
void main() {
  InteractiveSeatMap mapWidget(WidgetTester t) =>
      t.widget<InteractiveSeatMap>(find.byType(InteractiveSeatMap));

  Offset screenOf(WidgetTester t, String id) {
    final map = mapWidget(t);
    final local =
        map.view.transform.worldToScreen(map.layout.rectOfId(id)!.center);
    return t.getTopLeft(find.byType(InteractiveSeatMap)) + local;
  }

  Set<String> selectedIds(WidgetTester t) =>
      mapWidget(t).seating.selectedSeats.map((s) => s.id).toSet();

  void setPortrait(WidgetTester t) {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
  }

  // Điểm chạm phải nằm trong vùng map và không bị nút Reset View che.
  bool tappable(WidgetTester t, Offset p) {
    final mapRect = t.getRect(find.byType(InteractiveSeatMap)).deflate(2);
    final resetRect = t.getRect(find.byTooltip('Reset View')).inflate(4);
    return mapRect.contains(p) && !resetRect.contains(p);
  }

  Future<void> sweepAllSeats(WidgetTester t, String label) async {
    final map = mapWidget(t);
    final seating = map.seating;
    var tested = 0;
    for (final seat in List<Seat>.of(seating.seats)) {
      final p = screenOf(t, seat.id);
      if (!tappable(t, p)) continue;
      tested++;

      final before = selectedIds(t);
      await t.tapAt(p);
      await t.pump();
      final after = selectedIds(t);

      if (seat.status == SeatStatus.available) {
        final expected = seat.pairId == null
            ? {seat.id}
            : seating.seats
                .where((s) => s.pairId == seat.pairId)
                .map((s) => s.id)
                .toSet();
        expect(after, {...before, ...expected},
            reason: '$label: chạm ${seat.id}');
        // Chọn ghế làm thanh tóm tắt đổi chiều cao -> khung map dịch chỗ.
        // Tính lại điểm chạm; nếu không còn chạm tới được thì bỏ chọn bằng controller.
        final p2 = screenOf(t, seat.id);
        if (tappable(t, p2)) {
          await t.tapAt(p2);
        } else {
          seating.toggleSeat(seating.seats.indexWhere((s) => s.id == seat.id));
        }
        await t.pump();
        expect(selectedIds(t), before,
            reason: '$label: bỏ chọn ${seat.id} phải về đúng như trước');
      } else {
        expect(after, before,
            reason: '$label: ${seat.id} (${seat.status}) không được đổi');
      }
    }
    expect(tested, greaterThan(0), reason: '$label: không có ghế nào để thử');
  }

  testWidgets('chạm cả 180 ghế ở góc nhìn mặc định', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await sweepAllSeats(tester, 'fit');
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('chạm các ghế nhìn thấy sau Zoom 2x, 3x, 4x quanh nhiều điểm',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final size = tester.getSize(find.byType(InteractiveSeatMap));

    final focals = <String, Offset>{
      'giữa': size.center(Offset.zero),
      'góc trên trái': Offset(size.width * 0.2, size.height * 0.2),
      'góc dưới phải': Offset(size.width * 0.8, size.height * 0.8),
    };
    for (final factor in [2.0, 3.0, 4.0]) {
      for (final e in focals.entries) {
        view.resetView();
        await tester.pumpAndSettle();
        view.zoomAt(e.value, factor);
        await tester.pump();
        expect(view.transform.scale, lessThanOrEqualTo(view.maxScale + 1e-9));
        await sweepAllSeats(tester, 'zoom ${factor}x quanh ${e.key}');
      }
    }
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('chạm đúng ghế sau Zoom + nhiều lần Pan bằng gesture thật',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final center = tester.getCenter(find.byType(InteractiveSeatMap));

    view.zoomAt(tester.getSize(find.byType(InteractiveSeatMap)).center(Offset.zero), 2.5);
    await tester.pump();

    for (final d in const [
      Offset(-120, -80),
      Offset(200, 60),
      Offset(-50, 150),
    ]) {
      await tester.dragFrom(center, d);
      await tester.pump();
      await sweepAllSeats(tester, 'sau pan $d');
    }
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('Pinch hai ngón: scale tăng, rồi chạm vẫn đúng ghế',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final c = tester.getCenter(find.byType(InteractiveSeatMap));
    final before = view.transform.scale;

    final f1 = await tester.startGesture(c - const Offset(30, 0));
    final f2 = await tester.startGesture(c + const Offset(30, 0));
    for (var i = 0; i < 10; i++) {
      await f1.moveBy(const Offset(-12, 0));
      await f2.moveBy(const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await f1.up();
    await f2.up();
    await tester.pump();

    expect(view.transform.scale, greaterThan(before * 1.5),
        reason: 'hai ngón tách ra phải phóng to');
    expect(view.transform.scale, lessThanOrEqualTo(view.maxScale + 1e-9));
    await sweepAllSeats(tester, 'sau pinch');

    // Chụm lại thật nhiều: không được nhỏ hơn minScale.
    final g1 = await tester.startGesture(c - const Offset(150, 0));
    final g2 = await tester.startGesture(c + const Offset(150, 0));
    for (var i = 0; i < 20; i++) {
      await g1.moveBy(const Offset(14, 0));
      await g2.moveBy(const Offset(-14, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g1.up();
    await g2.up();
    await tester.pump();
    expect(view.transform.scale, greaterThanOrEqualTo(view.minScale - 1e-9));
  });

  testWidgets('Pan bị giới hạn: kéo cực xa vẫn còn thấy một phần sơ đồ',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final map = mapWidget(tester);
    final view = map.view;
    final viewport = tester.getSize(find.byType(InteractiveSeatMap));

    for (final d in const [
      Offset(-5000, 0),
      Offset(5000, 0),
      Offset(0, -5000),
      Offset(0, 5000),
    ]) {
      await tester.dragFrom(tester.getCenter(find.byType(InteractiveSeatMap)), d);
      await tester.pump();
      final t = view.transform;
      final content = Rect.fromPoints(
        t.worldToScreen(Offset.zero),
        t.worldToScreen(Offset(
            map.layout.worldSize.width, map.layout.worldSize.height)),
      );
      expect(content.overlaps(Offset.zero & viewport), isTrue,
          reason: 'sơ đồ bị kéo ra ngoài hoàn toàn sau kéo $d');
    }
  });

  testWidgets('Reset View sau Zoom: về mặc định, giữ nguyên ghế đã chọn',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;

    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.tapAt(screenOf(tester, 'K05')); // couple -> K05, K06
    await tester.pump();
    final selectedBefore = selectedIds(tester);
    expect(selectedBefore, {'C03', 'K05', 'K06'});

    view.zoomAt(tester.getSize(find.byType(InteractiveSeatMap)).center(Offset.zero), 3);
    await tester.pump();
    await tester.dragFrom(
        tester.getCenter(find.byType(InteractiveSeatMap)), const Offset(-80, 40));
    await tester.pump();
    expect(selectedIds(tester), selectedBefore);

    await tester.tap(find.byTooltip('Reset View'));
    await tester.pumpAndSettle();
    final fit = view.defaultTransform;
    expect(view.transform.scale, closeTo(fit.scale, 1e-9));
    expect(view.transform.offset.dx, closeTo(fit.offset.dx, 1e-6));
    expect(view.transform.offset.dy, closeTo(fit.offset.dy, 1e-6));
    expect(selectedIds(tester), selectedBefore);
  });

  testWidgets('xoay màn hình khi đang Zoom: giữ ghế đã chọn và mức zoom tương đối',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;

    await tester.tapAt(screenOf(tester, 'F08'));
    await tester.pump();
    view.zoomAt(tester.getSize(find.byType(InteractiveSeatMap)).center(Offset.zero), 2);
    await tester.pump();
    final ratioBefore = view.transform.scale / view.minScale;

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(selectedIds(tester), {'F08'});
    expect(view.transform.scale / view.minScale, closeTo(ratioBefore, 1e-6));

    tester.view.physicalSize = const Size(1170, 2532);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(selectedIds(tester), {'F08'});
  });
}
