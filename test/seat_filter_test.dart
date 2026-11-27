import 'package:cineseat/controllers/seating_controller.dart';
import 'package:cineseat/models/seat_filter.dart';
import 'package:cineseat/models/seat_status.dart';
import 'package:cineseat/models/seat_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SeatingController c;
  int idx(String id) => c.seats.indexWhere((s) => s.id == id);
  int count(SeatFilter f) => c.seats.where(f.matches).length;

  setUp(() => c = SeatingController());
  tearDown(() => c.dispose());

  group('SeatFilter.matches', () {
    test('không có điều kiện: mọi ghế khớp, isActive=false', () {
      expect(SeatFilter.none.isActive, isFalse);
      expect(count(SeatFilter.none), 180);
    });

    test('tìm theo mã: không phân biệt hoa/thường, "b5" = "B05"', () {
      for (final q in ['B05', 'b5', ' b05 ', 'B5', 'h12', 'A01', 'L15']) {
        final hits = c.seats.where(SeatFilter(query: q).matches).toList();
        expect(hits.length, 1, reason: q);
      }
      final b5 = c.seats.where(const SeatFilter(query: 'b5').matches).single;
      expect(b5.id, 'B05');
      final h12 = c.seats.where(const SeatFilter(query: 'h12').matches).single;
      expect(h12.id, 'H12');
    });

    test('chỉ một chữ cái = cả hàng (15 ghế)', () {
      expect(count(const SeatFilter(query: 'B')), 15);
      expect(count(const SeatFilter(query: 'l')), 15);
    });

    test('mã không hợp lệ hoặc không tồn tại: không ghế nào khớp', () {
      for (final q in ['M1', 'A0', 'A16', 'A100', 'xyz', '12', 'A-1']) {
        expect(count(SeatFilter(query: q)), 0, reason: q);
      }
    });

    test('lọc theo loại ghế: Standard 77, VIP 75, Couple 28', () {
      expect(count(const SeatFilter(types: {SeatType.standard})), 77);
      expect(count(const SeatFilter(types: {SeatType.vip})), 75);
      expect(count(const SeatFilter(types: {SeatType.couple})), 28);
      // Trong một nhóm là OR.
      expect(
        count(const SeatFilter(types: {SeatType.vip, SeatType.couple})),
        103,
      );
    });

    test('lọc theo trạng thái khớp đúng số ghế có trạng thái đó', () {
      for (final s in SeatStatus.values) {
        expect(
          count(SeatFilter(statuses: {s})),
          c.seats.where((x) => x.status == s).length,
          reason: s.name,
        );
      }
    });

    test('các nhóm kết hợp bằng AND', () {
      final f = const SeatFilter(
        types: {SeatType.vip},
        query: 'F',
      );
      expect(count(f), 15);
      final g = const SeatFilter(types: {SeatType.standard}, query: 'F');
      expect(count(g), 0);
    });

    test('toggleType/toggleStatus bật rồi tắt trả về đúng ban đầu', () {
      final f = SeatFilter.none.toggleType(SeatType.vip);
      expect(f.types, {SeatType.vip});
      expect(f.conditionCount, 1);
      expect(f.toggleType(SeatType.vip), SeatFilter.none);
      expect(SeatFilter.none.toggleStatus(SeatStatus.booked).statuses,
          {SeatStatus.booked});
    });
  });

  group('SeatingController + bộ lọc', () {
    test('setFilter cập nhật matchCount, clearFilter trả về đủ 180', () {
      c.setFilter(const SeatFilter(types: {SeatType.vip}));
      expect(c.isFiltering, isTrue);
      expect(c.matchCount, 75);
      expect(c.isMatch(idx('F02')), isTrue);
      expect(c.isMatch(idx('C03')), isFalse);
      c.clearFilter();
      expect(c.isFiltering, isFalse);
      expect(c.matchCount, 180);
    });

    test('đổi bộ lọc không đổi trạng thái chọn của ghế nào', () {
      c.toggleSeat(idx('C03'));
      c.toggleSeat(idx('K05'));
      final before = c.selectedSeats.map((s) => s.id).toList();
      c.setFilter(const SeatFilter(types: {SeatType.vip}));
      c.setFilter(const SeatFilter(query: 'zzz'));
      c.clearFilter();
      expect(c.selectedSeats.map((s) => s.id).toList(), before);
    });

    test('ghế bị mờ không chọn THÊM được', () {
      c.setFilter(const SeatFilter(types: {SeatType.vip}));
      expect(c.toggleSeat(idx('C03')), isFalse);
      expect(c.selectedSeats, isEmpty);
      expect(c.toggleSeat(idx('F02')), isTrue);
      expect(c.selectedSeats.map((s) => s.id), ['F02']);
    });

    test('ghế đang chọn bị mờ: giữ nguyên chọn, vẫn nằm trong danh sách, bỏ chọn được',
        () {
      c.toggleSeat(idx('F02'));
      c.setFilter(const SeatFilter(types: {SeatType.standard}));
      expect(c.isMatch(idx('F02')), isFalse);
      expect(c.selectedSeats.map((s) => s.id), ['F02']);
      expect(c.selectionItems.single.label, 'F02');
      expect(c.totalPrice, 120000);
      expect(c.toggleSeat(idx('F02')), isTrue);
      expect(c.selectedSeats, isEmpty);
    });

    test('Couple khớp theo cặp: tìm K05 thì K06 cũng khớp và chọn được cả cặp', () {
      c.setFilter(const SeatFilter(query: 'K05'));
      expect(c.isMatch(idx('K05')), isTrue);
      expect(c.isMatch(idx('K06')), isTrue);
      expect(c.matchCount, 2);
      expect(c.toggleSeat(idx('K06')), isTrue);
      expect(c.selectedSeats.map((s) => s.id), ['K05', 'K06']);
    });

    test('lọc theo trạng thái: chọn ghế làm ghế đó thôi khớp "Còn trống" nhưng vẫn được giữ',
        () {
      c.setFilter(const SeatFilter(statuses: {SeatStatus.available}));
      expect(c.isMatch(idx('C03')), isTrue);
      c.toggleSeat(idx('C03'));
      expect(c.isMatch(idx('C03')), isFalse);
      expect(c.selectedSeats.map((s) => s.id), ['C03']);
    });

    test('ghế đã đặt / bị khóa vẫn không chọn được dù khớp bộ lọc', () {
      c.setFilter(const SeatFilter(statuses: {SeatStatus.booked}));
      final booked = c.seats.indexWhere((s) => s.status == SeatStatus.booked);
      expect(c.isMatch(booked), isTrue);
      expect(c.toggleSeat(booked), isFalse);
      expect(c.selectedSeats, isEmpty);
    });
  });
}
