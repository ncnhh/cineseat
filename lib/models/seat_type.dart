/// Loại ghế. Quyết định giá vé và hình dạng vẽ (ở milestone sau).
enum SeatType {
  standard,
  vip,
  couple;

  String get label => switch (this) {
        SeatType.standard => 'Standard',
        SeatType.vip => 'VIP',
        SeatType.couple => 'Couple',
      };
}
