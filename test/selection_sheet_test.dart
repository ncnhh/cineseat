import 'package:cineseat/main.dart';
import 'package:cineseat/widgets/interactive_seat_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  Future<void> select(WidgetTester t, List<String> ids) async {
    for (final id in ids) {
      await t.tapAt(screenOf(t, id));
      await t.pump();
    }
  }

  Future<void> openSheet(WidgetTester t) async {
    await t.tap(find.byKey(const Key('sheet-toggle')));
    await t.pumpAndSettle();
  }

  testWidgets('chọn ghế không làm Canvas đổi kích thước', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final before = tester.getRect(find.byType(InteractiveSeatMap));
    await select(tester, ['C03', 'K05']);
    expect(tester.getRect(find.byType(InteractiveSeatMap)), before);
  });

  testWidgets('Canvas -> Sheet: mở sheet thấy đủ mục, Couple là 1 dòng',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await select(tester, ['C03', 'K05', 'F02']);
    expect(find.text('4 ghế đã chọn'), findsOneWidget);

    await openSheet(tester);
    expect(find.byKey(const Key('remove-C03')), findsOneWidget);
    expect(find.byKey(const Key('remove-F02')), findsOneWidget);
    expect(find.byKey(const Key('remove-K05')), findsOneWidget);
    expect(find.byKey(const Key('remove-K06')), findsNothing);
    expect(find.text('K05 + K06'), findsOneWidget);
  });

  testWidgets('Sheet -> Canvas: xóa từng mục cập nhật Canvas và tổng tiền',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await select(tester, ['C03', 'K05', 'F02']);
    await openSheet(tester);

    await tester.tap(find.byKey(const Key('remove-K05')));
    await tester.pumpAndSettle();
    expect(selectedIds(tester), {'C03', 'F02'});
    expect(find.text('2 ghế đã chọn'), findsOneWidget);
    expect(find.text('200.000đ'), findsWidgets);

    await tester.tap(find.byKey(const Key('remove-C03')));
    await tester.tap(find.byKey(const Key('remove-F02')));
    await tester.pumpAndSettle();
    expect(selectedIds(tester), isEmpty);
    expect(find.text('Chưa chọn ghế'), findsOneWidget);
    expect(find.byKey(const Key('remove-C03')), findsNothing);
  });

  testWidgets('chạm một mục: thu gọn sheet, định vị ghế, giữ nguyên lựa chọn',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await select(tester, ['C03', 'K05']);
    final view = mapWidget(tester).view;
    final scaleBefore = view.transform.scale;

    await openSheet(tester);
    await tester.tap(find.byKey(const Key('locate-K05')));
    await tester.pumpAndSettle();

    expect(view.transform.scale, greaterThan(scaleBefore));
    final mapRect = tester.getRect(find.byType(InteractiveSeatMap));
    expect(mapRect.contains(screenOf(tester, 'K05')), isTrue);
    expect(selectedIds(tester), {'C03', 'K05', 'K06'});
    expect(find.byKey(const Key('remove-C03')), findsNothing,
        reason: 'sheet đã thu gọn');
  });

  testWidgets('xoay màn hình: sheet vẫn mở, danh sách giữ nguyên',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await select(tester, ['C03', 'F02']);
    await openSheet(tester);
    expect(find.byKey(const Key('remove-C03')), findsOneWidget);

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(selectedIds(tester), {'C03', 'F02'});
    expect(find.byKey(const Key('remove-C03')), findsOneWidget);
    expect(find.byKey(const Key('remove-F02')), findsOneWidget);
  });
}
