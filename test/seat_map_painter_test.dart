import 'dart:ui' as ui;

import 'package:cineseat/controllers/map_view_controller.dart';
import 'package:cineseat/controllers/seating_controller.dart';
import 'package:cineseat/layout/seat_layout.dart';
import 'package:cineseat/painters/seat_map_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SeatingController seating;
  late SeatLayout layout;
  late MapViewController view;
  late SeatMapPainter painter;

  setUp(() {
    seating = SeatingController();
    layout = SeatLayout.build(seating.seats);
    view = MapViewController(
        worldSize: layout.worldSize, vsync: const TestVSync());
    painter = SeatMapPainter(
        layout: layout, controller: seating, viewController: view);
  });
  tearDown(() {
    painter.dispose();
    view.dispose();
    seating.dispose();
  });

  int paintAt(ui.Size size) {
    view.updateViewport(size);
    final recorder = ui.PictureRecorder();
    painter.paint(ui.Canvas(recorder), size);
    recorder.endRecording().dispose();
    return painter.lastPaintedSeatCount;
  }

  test('góc nhìn mặc định: vẽ đủ 180 ghế trên một Canvas (dọc)', () {
    expect(paintAt(const ui.Size(390, 600)), 180);
  });

  test('góc nhìn mặc định: vẽ đủ 180 ghế sau khi xoay ngang', () {
    paintAt(const ui.Size(390, 600));
    expect(paintAt(const ui.Size(520, 366)), 180);
  });

  test('vẫn vẽ đủ 180 ghế khi có ghế Selected', () {
    seating.toggleSeat(seating.seats.indexWhere((s) => s.id == 'F07'));
    seating.toggleSeat(seating.seats.indexWhere((s) => s.id == 'K07'));
    expect(paintAt(const ui.Size(390, 600)), 180);
  });

  test('zoom tối đa: chỉ vẽ ghế đang nhìn thấy (bỏ ghế ngoài màn hình)', () {
    paintAt(const ui.Size(390, 600));
    view.zoomAt(const ui.Offset(10, 10), 1000);
    expect(view.transform.scale, view.maxScale);
    final n = paintAt(const ui.Size(390, 600));
    expect(n, inInclusiveRange(1, 179));
  });

  test('shouldRepaint chỉ true khi đổi layout / controller', () {
    final same = SeatMapPainter(
        layout: layout, controller: seating, viewController: view);
    final other = SeatMapPainter(
      layout: SeatLayout.build(seating.seats),
      controller: seating,
      viewController: view,
    );
    expect(painter.shouldRepaint(same), isFalse);
    expect(painter.shouldRepaint(other), isTrue);
    same.dispose();
    other.dispose();
  });
}
