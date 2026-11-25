import 'package:flutter/foundation.dart';

import '../data/mock_seat_data.dart';
import '../data/ticket_prices.dart';
import '../models/seat.dart';
import '../models/seat_status.dart';

/// Nguồn dữ liệu duy nhất cho Canvas, thanh tóm tắt (và Bottom Sheet, Filter
/// ở các milestone sau). Không phụ thuộc lớp vẽ.
class SeatingController extends ChangeNotifier {
  SeatingController({List<Seat>? seats})
      : _seats = List<Seat>.unmodifiable(seats ?? MockSeatData.generateSeats()) {
    _pairIndex = _buildPairIndex(_seats);
  }

  List<Seat> _seats;
  late final Map<String, List<int>> _pairIndex;

  /// Danh sách bất biến; mỗi lần đổi trạng thái tạo danh sách mới.
  List<Seat> get seats => _seats;

  List<Seat> get selectedSeats => _seats
      .where((s) => s.status == SeatStatus.selected)
      .toList(growable: false);

  int get totalPrice =>
      selectedSeats.fold(0, (sum, s) => sum + TicketPrices.of(s.type));

  static Map<String, List<int>> _buildPairIndex(List<Seat> seats) {
    final map = <String, List<int>>{};
    for (var i = 0; i < seats.length; i++) {
      final id = seats[i].pairId;
      if (id != null) map.putIfAbsent(id, () => []).add(i);
    }
    return map;
  }

  /// Chọn / bỏ chọn ghế theo chỉ số. Ghế Couple chọn hoặc bỏ cả cặp (atomic).
  /// Trả về false (và không đổi gì) nếu ghế đã đặt/bị khóa hoặc chỉ số sai.
  bool toggleSeat(int index) {
    if (index < 0 || index >= _seats.length) return false;
    final seat = _seats[index];
    if (!seat.status.isInteractive) return false;

    final members = seat.pairId == null
        ? <int>[index]
        : (_pairIndex[seat.pairId] ?? <int>[index]);
    if (members.any((i) => !_seats[i].status.isInteractive)) return false;

    final target = seat.status == SeatStatus.selected
        ? SeatStatus.available
        : SeatStatus.selected;
    final changing = members.toSet();
    _seats = List<Seat>.unmodifiable([
      for (var i = 0; i < _seats.length; i++)
        changing.contains(i) ? _seats[i].copyWith(status: target) : _seats[i],
    ]);
    notifyListeners();
    return true;
  }
}
