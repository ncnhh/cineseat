import 'package:cineseat/main.dart';
import 'package:cineseat/models/seat_filter.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:cineseat/models/seat_type.dart';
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

  Future<void> typeQuery(WidgetTester t, String text) async {
    await t.enterText(find.byKey(const Key('search-field')), text);
    await t.pumpAndSettle();
  }

  TextField field(WidgetTester t) =>
      t.widget<TextField>(find.byKey(const Key('search-field')));

  testWidgets('tìm "b5": chip điều kiện, 1 kết quả, view đưa tới ghế; xóa tất cả',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final view = mapWidget(tester).view;
    final scaleBefore = view.transform.scale;

    await typeQuery(tester, 'b5');
    expect(find.byKey(const Key('chip-query')), findsOneWidget);
    expect(find.text('1 ghế phù hợp'), findsOneWidget);
    expect(mapWidget(tester).seating.filter.query, 'b5');
    expect(view.transform.scale, greaterThan(scaleBefore));
    final mapRect = tester.getRect(find.byType(InteractiveSeatMap));
    expect(mapRect.contains(screenOf(tester, 'B05')), isTrue);

    await tester.tap(find.byKey(const Key('chip-clear-all')));
    await tester.pumpAndSettle();
    expect(field(tester).controller!.text, isEmpty);
    expect(mapWidget(tester).seating.isFiltering, isFalse);
    expect(find.byKey(const Key('chip-query')), findsNothing);
  });

  testWidgets('tìm không có kết quả: hiện thông báo rõ, xóa được', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await typeQuery(tester, 'zzz');
    expect(find.byKey(const Key('filter-empty-message')), findsOneWidget);
    expect(find.byKey(const Key('filter-result-count')), findsNothing);

    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('filter-empty-message')), findsNothing);
    expect(mapWidget(tester).seating.isFiltering, isFalse);
  });

  testWidgets('tìm cả hàng "F": 15 ghế phù hợp', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await typeQuery(tester, 'F');
    expect(find.text('15 ghế phù hợp'), findsOneWidget);
  });

  testWidgets('bảng lọc: chọn VIP -> chip + 75 ghế; bỏ chip -> hết lọc',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());

    await tester.tap(find.byKey(const Key('filter-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-type-vip')));
    await tester.pumpAndSettle();
    expect(mapWidget(tester).seating.filter.types, {SeatType.vip});
    expect(mapWidget(tester).seating.matchCount, 75);

    await tester.tap(find.byKey(const Key('filter-sheet-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chip-type-vip')), findsOneWidget);
    expect(find.text('75 ghế phù hợp'), findsOneWidget);

    // Bỏ chip bằng nút xóa của chip.
    await tester.tap(find.descendant(
      of: find.byKey(const Key('chip-type-vip')),
      matching: find.byIcon(Icons.cancel),
    ));
    await tester.pumpAndSettle();
    expect(mapWidget(tester).seating.isFiltering, isFalse);
  });

  testWidgets('trạng thái lọc: chọn "Đã đặt" cho kết quả khớp số ghế đã đặt',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final seating = mapWidget(tester).seating;
    final booked =
        seating.seats.where((s) => s.status == SeatStatus.booked).length;

    await tester.tap(find.byKey(const Key('filter-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-status-booked')));
    await tester.pumpAndSettle();
    expect(seating.matchCount, booked);
  });

  testWidgets('ghế mờ không chọn thêm được; ghế đang chọn bị mờ vẫn bỏ chọn được',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final seating = mapWidget(tester).seating;

    seating.setFilter(seating.filter.toggleType(SeatType.vip));
    await tester.pump();
    await tester.tapAt(screenOf(tester, 'E03')); // Standard -> mờ (nằm dưới banner)
    await tester.pump();
    expect(selectedIds(tester), isEmpty);

    await tester.tapAt(screenOf(tester, 'F02')); // VIP -> chọn được
    await tester.pump();
    expect(selectedIds(tester), {'F02'});

    // Đổi sang lọc Standard: F02 bị mờ nhưng vẫn được chọn.
    seating.setFilter(const SeatFilter(types: {SeatType.standard}));
    await tester.pump();
    expect(selectedIds(tester), {'F02'});
    expect(find.text('1 ghế đã chọn'), findsOneWidget);

    await tester.tapAt(screenOf(tester, 'F02')); // bỏ chọn trên Canvas
    await tester.pump();
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('Bottom Sheet vẫn đủ mục khi lọc làm mờ ghế đã chọn', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    final seating = mapWidget(tester).seating;

    await tester.tapAt(screenOf(tester, 'F02'));
    await tester.pump();
    seating.setFilter(const SeatFilter(types: {SeatType.standard}));
    await tester.pump();

    await tester.tap(find.byKey(const Key('sheet-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('remove-F02')), findsOneWidget);
    await tester.tap(find.byKey(const Key('remove-F02')));
    await tester.pumpAndSettle();
    expect(selectedIds(tester), isEmpty);
  });

  testWidgets('Reset View không xóa bộ lọc và không xóa ghế đã chọn',
      (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.pump();
    await typeQuery(tester, 'b5');

    await tester.tap(find.byTooltip('Reset View'));
    await tester.pumpAndSettle();
    expect(mapWidget(tester).seating.filter.query, 'b5');
    expect(field(tester).controller!.text, 'b5');
    expect(selectedIds(tester), {'C03'});
  });

  testWidgets('xoay màn hình: giữ chữ đã gõ, bộ lọc và ghế đã chọn', (tester) async {
    setPortrait(tester);
    await tester.pumpWidget(const CineSeatApp());
    await tester.tapAt(screenOf(tester, 'C03'));
    await tester.pump();
    await typeQuery(tester, 'b5');

    tester.view.physicalSize = const Size(2532, 1170);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(field(tester).controller!.text, 'b5');
    expect(mapWidget(tester).seating.filter.query, 'b5');
    expect(find.byKey(const Key('chip-query')), findsOneWidget);
    expect(selectedIds(tester), {'C03'});

    tester.view.physicalSize = const Size(1170, 2532);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(field(tester).controller!.text, 'b5');
  });
}
