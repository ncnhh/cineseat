import 'package:cineseat/main.dart';
import 'package:cineseat/painters/seat_map_painter.dart';
import 'package:cineseat/widgets/interactive_seat_map.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Finder mapCanvas() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is SeatMapPainter);

  InteractiveSeatMap mapWidget(WidgetTester tester) =>
      tester.widget<InteractiveSeatMap>(find.byType(InteractiveSeatMap));

  // Vị trí màn hình (toàn cục) của tâm một ghế, tính bằng đúng ViewTransform đang dùng.
  Offset screenOf(WidgetTester tester, String id) {
    final map = mapWidget(tester);
    final local = map.view.transform.worldToScreen(
      map.layout.rectOfId(id)!.center,
    );
    return tester.getTopLeft(find.byType(InteractiveSeatMap)) + local;
  }

  Set<String> selectedIds(WidgetTester tester) =>
      mapWidget(tester).seating.selectedSeats.map((s) => s.id).toSet();

  void setPortrait(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('dọc: đúng MỘT Canvas sơ đồ, chưa chọn ghế, không lỗi layout',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    expect(tester.takeException(), isNull);
    expect(mapCanvas(), findsOneWidget);
    expect(find.text('CINESEAT'), findsOneWidget);
    expect(find.text('Chưa chọn ghế'), findsOneWidget);
  });

  testWidgets('ngang: vẫn một Canvas, không lỗi layout', (tester) async {
    tester.view.physicalSize = const Size(2532, 1170);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CineSeatApp());
    expect(tester.takeException(), isNull);
    expect(mapCanvas(), findsOneWidget);
  });

  testWidgets('chạm chọn / bỏ chọn ghế, thanh tóm tắt cập nhật ngay',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());

    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.pump();
    expect(selectedIds(tester), {'C03'});
    expect(find.text('1 ghế đã chọn'), findsOneWidget);

    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.pump();
    expect(selectedIds(tester), isEmpty);
    expect(find.text('Chưa chọn ghế'), findsOneWidget);
  });

  testWidgets('chạm ghế đã đặt / bị khóa / lối đi: không đổi gì', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());

    await tester.tapAt(screenOf(tester, 'A03')); // booked
    await tester.tapAt(screenOf(tester, 'A01')); // locked
    final a8 = screenOf(tester, 'A08');
    final a9 = screenOf(tester, 'A09');
    await tester.tapAt((a8 + a9) / 2); // lối đi
    await tester.pump();
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('hit-testing vẫn đúng sau Pan; Reset View đưa về mặc định',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final fit = view.defaultTransform;

    await tester.drag(find.byType(InteractiveSeatMap), const Offset(-60, -40));
    await tester.pump();
    expect(view.transform.offset, isNot(fit.offset));

    await tester.tapAt(screenOf(tester, 'D05'));
    await tester.pump();
    expect(selectedIds(tester), {'D05'});

    await tester.tap(find.byTooltip('Reset View'));
    await tester.pumpAndSettle();
    expect(view.transform.scale, closeTo(fit.scale, 1e-9));
    expect(view.transform.offset.dx, closeTo(fit.offset.dx, 1e-6));
    expect(view.transform.offset.dy, closeTo(fit.offset.dy, 1e-6));
    expect(selectedIds(tester), {'D05'}); // Reset View không xóa lựa chọn
  });

  testWidgets('hit-testing vẫn đúng sau Zoom (lăn chuột quanh con trỏ)',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final scaleBefore = view.transform.scale;

    final center = tester.getCenter(find.byType(InteractiveSeatMap));
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(center));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, -150)));
    await tester.pump();
    expect(view.transform.scale, greaterThan(scaleBefore));

    final p = screenOf(tester, 'F08');
    expect(tester.getRect(find.byType(InteractiveSeatMap)).contains(p), isTrue,
        reason: 'F08 phải còn nằm trong vùng nhìn thấy sau khi zoom');
    await tester.tapAt(p);
    await tester.pump();
    expect(selectedIds(tester), {'F08'});
  });

  testWidgets('ghế Couple: chạm một nửa chọn cả cặp', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await tester.tapAt(screenOf(tester, 'K07'));
    await tester.pump();
    expect(selectedIds(tester), {'K07', 'K08'});
    expect(find.text('2 ghế đã chọn'), findsOneWidget);
  });

  testWidgets('xoay màn hình giữ nguyên ghế đã chọn', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.pump();
    expect(find.text('1 ghế đã chọn'), findsOneWidget);

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(selectedIds(tester), {'C03'});
    expect(find.text('1 ghế đã chọn'), findsOneWidget);
  });
}
