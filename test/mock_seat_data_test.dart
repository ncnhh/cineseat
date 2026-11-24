import 'package:cineseat/data/mock_seat_data.dart';
import 'package:cineseat/data/ticket_prices.dart';
import 'package:cineseat/models/seat.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:cineseat/models/seat_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<Seat> seats;

  setUp(() => seats = MockSeatData.generateSeats());

  test('tạo đúng 180 ghế với id duy nhất', () {
    expect(seats.length, 180);
    expect(seats.map((s) => s.id).toSet().length, 180);
  });

  test('id đúng định dạng A01..L15', () {
    expect(seats.first.id, 'A01');
    expect(seats.last.id, 'L15');
    expect(seats.any((s) => s.id == 'H12'), isTrue);
  });

  test('số lượng theo loại: 77 Standard, 75 VIP, 28 Couple', () {
    int count(SeatType t) => seats.where((s) => s.type == t).length;
    expect(count(SeatType.standard), 77);
    expect(count(SeatType.vip), 75);
    expect(count(SeatType.couple), 28);
  });

  test('mỗi pairId có đúng 2 ghế liền kề cùng hàng, cùng trạng thái', () {
    final groups = <String, List<Seat>>{};
    for (final s in seats.where((s) => s.pairId != null)) {
      groups.putIfAbsent(s.pairId!, () => []).add(s);
    }
    expect(groups.length, 14);
    for (final pair in groups.values) {
      expect(pair.length, 2);
      expect(pair[0].rowLabel, pair[1].rowLabel);
      expect((pair[0].number - pair[1].number).abs(), 1);
      expect(pair[0].status, pair[1].status);
      expect(pair.every((s) => s.type == SeatType.couple), isTrue);
    }
  });

  test('có đủ trạng thái available, booked, locked; chưa có selected', () {
    bool has(SeatStatus st) => seats.any((s) => s.status == st);
    expect(has(SeatStatus.available), isTrue);
    expect(has(SeatStatus.booked), isTrue);
    expect(has(SeatStatus.locked), isTrue);
    expect(has(SeatStatus.selected), isFalse);
  });

  test('dữ liệu ổn định giữa các lần sinh', () {
    final again = MockSeatData.generateSeats();
    for (var i = 0; i < seats.length; i++) {
      expect(again[i].id, seats[i].id);
      expect(again[i].status, seats[i].status);
    }
  });

  test('copyWith chỉ đổi status, giữ nguyên dữ liệu khác', () {
    final s = seats.firstWhere((s) => s.id == 'K01');
    final t = s.copyWith(status: SeatStatus.selected);
    expect(t.status, SeatStatus.selected);
    expect(t.id, s.id);
    expect(t.pairId, s.pairId);
    expect(s.status, SeatStatus.available);
  });

  test('giá vé: có đủ 3 loại, Couple theo cặp = 2 x giá ghế', () {
    expect(TicketPrices.of(SeatType.standard), 80000);
    expect(TicketPrices.of(SeatType.vip), 120000);
    expect(TicketPrices.of(SeatType.couple) * 2, 220000);
  });

  test('chỉ available/selected mới tương tác được', () {
    expect(SeatStatus.available.isInteractive, isTrue);
    expect(SeatStatus.selected.isInteractive, isTrue);
    expect(SeatStatus.booked.isInteractive, isFalse);
    expect(SeatStatus.locked.isInteractive, isFalse);
  });
}
