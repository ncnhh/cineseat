import '../models/seat_type.dart';

/// Bảng giá (VND, giả lập). Giá tính trên MỖI GHẾ.
/// Couple: 110.000 / ghế => 220.000 / cặp.
abstract final class TicketPrices {
  static const Map<SeatType, int> perSeat = {
    SeatType.standard: 80000,
    SeatType.vip: 120000,
    SeatType.couple: 110000,
  };

  static int of(SeatType type) => perSeat[type]!;
}
