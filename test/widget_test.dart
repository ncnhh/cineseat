import 'package:cineseat/main.dart';
import 'package:cineseat/painters/seat_map_painter.dart';
import 'package:cineseat/widgets/seat_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Finder mapCanvas() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is SeatMapPainter);

  testWidgets('BookingScreen dọc: đúng MỘT Canvas sơ đồ, không lỗi layout',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CineSeatApp());

    expect(tester.takeException(), isNull);
    expect(find.byType(SeatMapView), findsOneWidget);
    expect(mapCanvas(), findsOneWidget);
    expect(find.text('CINESEAT'), findsOneWidget);
    expect(find.text('5 ghế đã chọn'), findsOneWidget);
  });

  testWidgets('BookingScreen ngang: vẫn một Canvas, không lỗi layout',
      (tester) async {
    tester.view.physicalSize = const Size(2532, 1170);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const CineSeatApp());

    expect(tester.takeException(), isNull);
    expect(mapCanvas(), findsOneWidget);
  });

  testWidgets('xoay màn hình giữ nguyên ghế đã chọn', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    tester.view.physicalSize = const Size(1170, 2532);
    await tester.pumpWidget(const CineSeatApp());
    expect(find.text('5 ghế đã chọn'), findsOneWidget);

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('5 ghế đã chọn'), findsOneWidget);
  });
}
