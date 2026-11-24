/// Trạng thái của một ghế.
enum SeatStatus {
  available,
  selected,
  booked,
  locked;

  String get label => switch (this) {
        SeatStatus.available => 'Còn trống',
        SeatStatus.selected => 'Đang chọn',
        SeatStatus.booked => 'Đã đặt',
        SeatStatus.locked => 'Bị khóa',
      };

  /// Người dùng chỉ được tương tác với ghế trống hoặc ghế đang chọn.
  bool get isInteractive =>
      this == SeatStatus.available || this == SeatStatus.selected;
}
