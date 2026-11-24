import 'package:cineseat/controllers/seating_controller.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('khởi tạo: 180 ghế, chưa chọn, tổng tiền 0', () {
    final c = SeatingController();
    expect(c.seats.length, 180);
    expect(c.selectedSeats, isEmpty);
    expect(c.totalPrice, 0);
  });

  test('applyPreviewSelection chỉ chọn ghế Available và tính đúng tiền', () {
    final c = SeatingController();
    // A03 đang Booked -> không được chọn.
    c.applyPreviewSelection(['F07', 'F08', 'K07', 'K08', 'C09', 'A03']);
    expect(c.selectedSeats.map((s) => s.id).toSet(),
        {'F07', 'F08', 'K07', 'K08', 'C09'});
    expect(c.seats.firstWhere((s) => s.id == 'A03').status, SeatStatus.booked);
    // 2 VIP (120k) + 2 Couple (110k) + 1 Standard (80k)
    expect(c.totalPrice, 2 * 120000 + 2 * 110000 + 80000);
  });

  test('notifyListeners khi có thay đổi, không notify khi không đổi', () {
    final c = SeatingController();
    var calls = 0;
    c.addListener(() => calls++);
    c.applyPreviewSelection(['F07']);
    expect(calls, 1);
    c.applyPreviewSelection(['F07']); // đã selected -> không đổi
    c.applyPreviewSelection(['A03']); // booked -> không đổi
    expect(calls, 1);
  });

  test('danh sách ghế là bất biến', () {
    final c = SeatingController();
    expect(() => c.seats.removeLast(), throwsUnsupportedError);
  });
}
