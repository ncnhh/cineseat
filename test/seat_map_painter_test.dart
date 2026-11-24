import 'dart:ui' as ui;

import 'package:cineseat/controllers/seating_controller.dart';
import 'package:cineseat/layout/seat_layout.dart';
import 'package:cineseat/painters/seat_map_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  int paintOnce(SeatMapPainter painter, ui.Size size) {
    final recorder = ui.PictureRecorder();
    painter.paint(ui.Canvas(recorder), size);
    recorder.endRecording().dispose();
    return painter.lastPaintedSeatCount;
  }

  test('Canvas vẽ đúng 180 ghế (dọc và ngang)', () {
    final controller = SeatingController();
    final layout = SeatLayout.build(controller.seats);
    final painter = SeatMapPainter(layout: layout, controller: controller);

    expect(paintOnce(painter, const ui.Size(390, 600)), 180);
    expect(paintOnce(painter, const ui.Size(520, 366)), 180);

    painter.dispose();
    controller.dispose();
  });

  test('vẫn vẽ đủ 180 ghế khi có ghế Selected', () {
    final controller = SeatingController()
      ..applyPreviewSelection(['F07', 'F08', 'K07', 'K08']);
    final layout = SeatLayout.build(controller.seats);
    final painter = SeatMapPainter(layout: layout, controller: controller);
    expect(paintOnce(painter, const ui.Size(390, 600)), 180);
    painter.dispose();
    controller.dispose();
  });

  test('shouldRepaint chỉ true khi đổi layout hoặc controller', () {
    final controller = SeatingController();
    final layout = SeatLayout.build(controller.seats);
    final a = SeatMapPainter(layout: layout, controller: controller);
    final same = SeatMapPainter(layout: layout, controller: controller);
    final other = SeatMapPainter(
      layout: SeatLayout.build(controller.seats),
      controller: controller,
    );
    expect(a.shouldRepaint(same), isFalse);
    expect(a.shouldRepaint(other), isTrue);
    for (final p in [a, same, other]) {
      p.dispose();
    }
    controller.dispose();
  });
}
