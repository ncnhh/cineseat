import '../models/seat.dart';
import '../models/seat_status.dart';
import '../models/seat_type.dart';

/// Sinh dữ liệu ghế giả lập: 12 hàng (A-L) x 15 cột = 180 ghế.
///
/// - Hàng A-E: Standard
/// - Hàng F-J: VIP
/// - Hàng K-L: Couple. Cột 1-14 ghép thành 7 cặp (1-2, 3-4, ...),
///   cột 15 là ghế Standard đơn.
///
/// Dữ liệu cố định (không random) để test và demo lặp lại được.
abstract final class MockSeatData {
  static const int rowCount = 12;
  static const int columnCount = 15;
  static const String rowLabels = 'ABCDEFGHIJKL';

  static const Set<String> _booked = {
    'A03', 'A04', 'A05', 'B07', 'B08', 'C10', 'C11', 'C12', 'D02', 'E13',
    'E14', 'F05', 'F06', 'G08', 'G09', 'G10', 'H04', 'H11', 'I07', 'J12',
    'J13', 'K03', 'K04', 'L09', 'L10',
  };

  static const Set<String> _locked = {
    'A01', 'E08', 'F15', 'J01', 'K15', 'L05', 'L06',
  };

  static String seatId(String rowLabel, int number) =>
      '$rowLabel${number.toString().padLeft(2, '0')}';

  static List<Seat> generateSeats() {
    final seats = <Seat>[];
    for (var r = 0; r < rowCount; r++) {
      final label = rowLabels[r];
      for (var n = 1; n <= columnCount; n++) {
        final id = seatId(label, n);
        final isCoupleRow = r >= 10;
        final isCouple = isCoupleRow && n <= 14;

        final type = isCouple
            ? SeatType.couple
            : (r >= 5 && r <= 9 ? SeatType.vip : SeatType.standard);

        seats.add(Seat(
          id: id,
          rowLabel: label,
          number: n,
          type: type,
          status: _initialStatus(id),
          pairId: isCouple ? '$label-P${(n + 1) ~/ 2}' : null,
        ));
      }
    }
    return seats;
  }

  static SeatStatus _initialStatus(String id) {
    if (_booked.contains(id)) return SeatStatus.booked;
    if (_locked.contains(id)) return SeatStatus.locked;
    return SeatStatus.available;
  }
}
