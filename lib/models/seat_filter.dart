import 'seat.dart';
import 'seat_status.dart';
import 'seat_type.dart';

/// Điều kiện lọc/tìm ghế. Bất biến, thuần Dart (không phụ thuộc Widget).
///
/// Quy tắc: các nhóm điều kiện kết hợp bằng AND; trong một nhóm (loại ghế,
/// trạng thái) kết hợp bằng OR; nhóm rỗng nghĩa là "không lọc theo nhóm đó".
/// Tìm theo mã: "A01", "b5", " H12 " (không phân biệt hoa/thường, "b5" = "B05");
/// chỉ một chữ cái ("B") là cả hàng B. Mã không hợp lệ -> không ghế nào khớp.
class SeatFilter {
  const SeatFilter({
    this.types = const <SeatType>{},
    this.statuses = const <SeatStatus>{},
    this.query = '',
  });

  static const SeatFilter none = SeatFilter();

  final Set<SeatType> types;
  final Set<SeatStatus> statuses;
  final String query;

  bool get hasQuery => query.trim().isNotEmpty;
  bool get isActive => types.isNotEmpty || statuses.isNotEmpty || hasQuery;

  /// Số điều kiện đang áp dụng (mã tìm kiếm tính là 1).
  int get conditionCount =>
      types.length + statuses.length + (hasQuery ? 1 : 0);

  SeatFilter copyWith({
    Set<SeatType>? types,
    Set<SeatStatus>? statuses,
    String? query,
  }) =>
      SeatFilter(
        types: types ?? this.types,
        statuses: statuses ?? this.statuses,
        query: query ?? this.query,
      );

  SeatFilter toggleType(SeatType t) => copyWith(types: _toggled(types, t));
  SeatFilter toggleStatus(SeatStatus s) =>
      copyWith(statuses: _toggled(statuses, s));

  static Set<T> _toggled<T>(Set<T> set, T value) {
    final next = Set<T>.of(set);
    if (!next.remove(value)) next.add(value);
    return Set<T>.unmodifiable(next);
  }

  bool matches(Seat seat) {
    if (types.isNotEmpty && !types.contains(seat.type)) return false;
    if (statuses.isNotEmpty && !statuses.contains(seat.status)) return false;
    return _matchesQuery(seat);
  }

  static final RegExp _seatCode = RegExp(r'^([A-Za-z])\s*0*(\d{1,2})$');
  static final RegExp _rowOnly = RegExp(r'^([A-Za-z])$');

  bool _matchesQuery(Seat seat) {
    final q = query.trim();
    if (q.isEmpty) return true;
    final row = seat.rowLabel.toUpperCase();

    final code = _seatCode.firstMatch(q);
    if (code != null) {
      return row == code.group(1)!.toUpperCase() &&
          seat.number == int.parse(code.group(2)!);
    }
    final rowOnly = _rowOnly.firstMatch(q);
    if (rowOnly != null) return row == rowOnly.group(1)!.toUpperCase();
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is SeatFilter &&
      other.query == query &&
      other.types.length == types.length &&
      other.types.containsAll(types) &&
      other.statuses.length == statuses.length &&
      other.statuses.containsAll(statuses);

  @override
  int get hashCode => Object.hash(
        query,
        Object.hashAllUnordered(types),
        Object.hashAllUnordered(statuses),
      );
}
