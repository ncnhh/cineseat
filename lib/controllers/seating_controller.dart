import 'package:flutter/foundation.dart';

import '../data/mock_seat_data.dart';
import '../data/ticket_prices.dart';
import '../models/seat.dart';
import '../models/seat_status.dart';

/// Nguồn dữ liệu duy nhất cho Canvas, Bottom Sheet và Filter (các milestone sau).
/// Ở Milestone 3 chỉ giữ danh sách ghế + vài getter; logic chọn/bỏ chọn
/// đầy đủ sẽ làm ở Milestone 5.
class SeatingController extends ChangeNotifier {
  SeatingController({List<Seat>? seats})
      : _seats = List<Seat>.unmodifiable(seats ?? MockSeatData.generateSeats());

  List<Seat> _seats;

  /// Danh sách bất biến; mỗi lần đổi trạng thái sẽ tạo danh sách mới.
  List<Seat> get seats => _seats;

  List<Seat> get selectedSeats => _seats
      .where((s) => s.status == SeatStatus.selected)
      .toList(growable: false);

  int get totalPrice =>
      selectedSeats.fold(0, (sum, s) => sum + TicketPrices.of(s.type));

  /// TẠM THỜI (Milestone 3): chọn sẵn vài ghế để xem trạng thái Selected trên
  /// Canvas. Chỉ ghế đang Available mới được chọn. Sẽ xóa ở Milestone 5.
  void applyPreviewSelection(Iterable<String> ids) {
    final wanted = ids.toSet();
    var changed = false;
    _seats = List<Seat>.unmodifiable(_seats.map((s) {
      if (wanted.contains(s.id) && s.status == SeatStatus.available) {
        changed = true;
        return s.copyWith(status: SeatStatus.selected);
      }
      return s;
    }));
    if (changed) notifyListeners();
  }
}
