import 'seat_status.dart';
import 'seat_type.dart';

/// Dữ liệu thuần của một ghế. KHÔNG chứa tọa độ vẽ hay logic nghiệp vụ.
/// Hình học (Rect) sẽ do lớp layout riêng tính ở milestone 3.
class Seat {
  const Seat({
    required this.id,
    required this.rowLabel,
    required this.number,
    required this.type,
    this.status = SeatStatus.available,
    this.pairId,
  });

  /// Mã ghế, ví dụ "A01", "H12".
  final String id;

  /// Nhãn hàng: "A".."L".
  final String rowLabel;

  /// Số ghế trong hàng, bắt đầu từ 1.
  final int number;

  final SeatType type;
  final SeatStatus status;

  /// Ghế Couple: hai ghế của một cặp có cùng pairId. Ghế khác: null.
  final String? pairId;

  bool get isCouple => pairId != null;

  Seat copyWith({SeatStatus? status}) => Seat(
        id: id,
        rowLabel: rowLabel,
        number: number,
        type: type,
        status: status ?? this.status,
        pairId: pairId,
      );

  @override
  String toString() => 'Seat($id, ${type.name}, ${status.name})';
}
