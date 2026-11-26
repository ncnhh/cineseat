import 'seat_type.dart';

/// Một dòng trong danh sách ghế đã chọn (Bottom Sheet).
/// Ghế đơn: 1 dòng / 1 ghế. Ghế Couple: 1 dòng / 1 CẶP (2 ghế), nên không bao giờ trùng lặp.
class SelectionItem {
  const SelectionItem({
    required this.seatIds,
    required this.indexes,
    required this.type,
    required this.price,
  });

  /// Mã các ghế trong mục, ví dụ ["C03"] hoặc ["K05", "K06"].
  final List<String> seatIds;

  /// Chỉ số các ghế đó trong SeatingController.seats / SeatLayout.seatRects.
  final List<int> indexes;
  final SeatType type;

  /// Tổng giá của mục (VND). Couple: giá 2 ghế.
  final int price;

  /// Nhãn hiển thị: "C03" hoặc "K05 + K06".
  String get label => seatIds.join(' + ');

  /// Khóa ổn định, dùng làm Key cho widget.
  String get key => seatIds.first;

  bool get isPair => seatIds.length > 1;
}
