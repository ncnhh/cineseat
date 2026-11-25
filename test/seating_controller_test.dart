import 'package:cineseat/controllers/seating_controller.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SeatingController c;
  setUp(() => c = SeatingController());
  tearDown(() => c.dispose());

  int idx(String id) => c.seats.indexWhere((s) => s.id == id);
  Set<String> selected() => c.selectedSeats.map((s) => s.id).toSet();

  test('khởi tạo: 180 ghế, chưa chọn, tổng tiền 0', () {
    expect(c.seats.length, 180);
    expect(c.selectedSeats, isEmpty);
    expect(c.totalPrice, 0);
  });

  test('chọn rồi bỏ chọn ghế thường; ghế khác không bị ảnh hưởng', () {
    final before = c.seats.map((s) => s.status).toList();
    expect(c.toggleSeat(idx('C03')), isTrue);
    expect(selected(), {'C03'});
    for (var i = 0; i < c.seats.length; i++) {
      if (i != idx('C03')) expect(c.seats[i].status, before[i]);
    }
    expect(c.toggleSeat(idx('C03')), isTrue);
    expect(selected(), isEmpty);
    expect(c.seats.map((s) => s.status).toList(), before);
  });

  test('ghế đã đặt / bị khóa / chỉ số sai: bị từ chối, không notify', () {
    var calls = 0;
    c.addListener(() => calls++);
    expect(c.toggleSeat(idx('A03')), isFalse); // booked
    expect(c.toggleSeat(idx('A01')), isFalse); // locked
    expect(c.toggleSeat(-1), isFalse);
    expect(c.toggleSeat(180), isFalse);
    expect(calls, 0);
    expect(c.selectedSeats, isEmpty);
  });

  test('ghế Couple: chọn một nửa thì chọn cả cặp, bỏ một nửa thì bỏ cả cặp', () {
    expect(c.toggleSeat(idx('K07')), isTrue);
    expect(selected(), {'K07', 'K08'});
    expect(c.toggleSeat(idx('K08')), isTrue);
    expect(selected(), isEmpty);
  });

  test('ghế đơn cột 15 hàng Couple (L15) là ghế Standard, chọn riêng lẻ', () {
    expect(c.toggleSeat(idx('L15')), isTrue);
    expect(selected(), {'L15'});
  });

  test('tổng tiền theo loại: 2 VIP + 1 cặp Couple + 1 Standard = 540.000', () {
    for (final id in ['F07', 'F08', 'K07', 'C09']) {
      c.toggleSeat(idx(id));
    }
    expect(selected(), {'F07', 'F08', 'K07', 'K08', 'C09'});
    expect(c.totalPrice, 2 * 120000 + 2 * 110000 + 80000);
  });

  test('notify mỗi lần đổi trạng thái', () {
    var calls = 0;
    c.addListener(() => calls++);
    c.toggleSeat(idx('C03'));
    c.toggleSeat(idx('C03'));
    expect(calls, 2);
  });

  test('danh sách ghế là bất biến', () {
    expect(() => c.seats.removeLast(), throwsUnsupportedError);
    expect(c.seats[idx('C03')].status, SeatStatus.available);
  });
}
