import 'package:cineseat/controllers/seating_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SeatingController c;
  int idx(String id) => c.seats.indexWhere((s) => s.id == id);

  setUp(() => c = SeatingController());

  test('chưa chọn: không có mục nào', () {
    expect(c.selectionItems, isEmpty);
  });

  test('ghế đơn: mỗi ghế một mục, đúng giá, theo thứ tự hàng', () {
    c.toggleSeat(idx('F02'));
    c.toggleSeat(idx('C03'));
    final items = c.selectionItems;
    expect(items.map((i) => i.label), ['C03', 'F02']);
    expect(items.map((i) => i.price), [80000, 120000]);
    expect(items.every((i) => !i.isPair), isTrue);
  });

  test('Couple: cả cặp là MỘT mục, giá 2 ghế, không trùng lặp', () {
    c.toggleSeat(idx('K05'));
    final items = c.selectionItems;
    expect(items.length, 1);
    expect(items.single.seatIds, ['K05', 'K06']);
    expect(items.single.price, 220000);
    expect(items.single.isPair, isTrue);
    expect(c.selectedSeats.length, 2);
  });

  test('removeItem bỏ chọn đúng mục, cặp Couple bỏ cả hai ghế', () {
    c.toggleSeat(idx('C03'));
    c.toggleSeat(idx('K05'));
    final pair = c.selectionItems.firstWhere((i) => i.isPair);
    expect(c.removeItem(pair), isTrue);
    expect(c.selectedSeats.map((s) => s.id), ['C03']);
    expect(c.totalPrice, 80000);
    // Gọi lại với mục cũ: không đổi gì.
    expect(c.removeItem(pair), isFalse);
    expect(c.selectedSeats.map((s) => s.id), ['C03']);
  });

  test('tổng tiền khớp tổng giá các mục', () {
    for (final id in ['C03', 'F02', 'K05', 'E15']) {
      c.toggleSeat(idx(id));
    }
    expect(c.selectionItems.fold<int>(0, (n, i) => n + i.price), c.totalPrice);
  });
}
