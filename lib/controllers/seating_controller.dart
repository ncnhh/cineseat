import 'package:flutter/foundation.dart';

import '../data/mock_seat_data.dart';
import '../data/ticket_prices.dart';
import '../models/seat.dart';
import '../models/seat_filter.dart';
import '../models/selection_item.dart';
import '../models/seat_status.dart';

/// Nguồn dữ liệu duy nhất cho Canvas, thanh tóm tắt (và Bottom Sheet, Filter
/// ở các milestone sau). Không phụ thuộc lớp vẽ.
class SeatingController extends ChangeNotifier {
  SeatingController({List<Seat>? seats})
      : _seats = List<Seat>.unmodifiable(seats ?? MockSeatData.generateSeats()) {
    _pairIndex = _buildPairIndex(_seats);
    _recomputeMatch();
  }

  List<Seat> _seats;
  late final Map<String, List<int>> _pairIndex;

  SeatFilter _filter = SeatFilter.none;

  /// _match[i] = ghế i khớp bộ lọc. Ghế Couple khớp theo CẶP (một ghế khớp thì
  /// cả cặp khớp) để chọn/bỏ chọn cặp luôn nhất quán.
  late List<bool> _match;

  /// Danh sách bất biến; mỗi lần đổi trạng thái tạo danh sách mới.
  List<Seat> get seats => _seats;

  List<Seat> get selectedSeats => _seats
      .where((s) => s.status == SeatStatus.selected)
      .toList(growable: false);

  int get totalPrice =>
      selectedSeats.fold(0, (sum, s) => sum + TicketPrices.of(s.type));

  // ---- Bộ lọc / tìm kiếm ----

  SeatFilter get filter => _filter;
  bool get isFiltering => _filter.isActive;

  /// Ghế [index] có khớp bộ lọc hiện tại không (không lọc -> luôn true).
  bool isMatch(int index) => _match[index];

  int get matchCount => _match.where((m) => m).length;

  List<int> get matchIndexes => [
        for (var i = 0; i < _match.length; i++)
          if (_match[i]) i,
      ];

  /// Đặt điều kiện lọc. KHÔNG đổi trạng thái chọn của bất kỳ ghế nào.
  void setFilter(SeatFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    _recomputeMatch();
    notifyListeners();
  }

  void clearFilter() => setFilter(SeatFilter.none);

  void _recomputeMatch() {
    final raw = <bool>[for (final s in _seats) _filter.matches(s)];
    for (final members in _pairIndex.values) {
      final any = members.any((i) => raw[i]);
      for (final i in members) {
        raw[i] = any;
      }
    }
    _match = raw;
  }

  /// Danh sách mục đã chọn cho Bottom Sheet. Cặp Couple gộp thành 1 mục.
  List<SelectionItem> get selectionItems {
    final items = <SelectionItem>[];
    final seenPairs = <String>{};
    for (var i = 0; i < _seats.length; i++) {
      final seat = _seats[i];
      if (seat.status != SeatStatus.selected) continue;
      final pairId = seat.pairId;
      final indexes = pairId == null
          ? <int>[i]
          : (seenPairs.add(pairId) ? _pairIndex[pairId]! : null);
      if (indexes == null) continue;
      items.add(SelectionItem(
        seatIds: [for (final k in indexes) _seats[k].id],
        indexes: indexes,
        type: seat.type,
        price: indexes.length * TicketPrices.of(seat.type),
      ));
    }
    return items;
  }

  /// Bỏ chọn một mục (ghế đơn hoặc cả cặp Couple). Trả về false nếu không đổi gì.
  bool removeItem(SelectionItem item) {
    if (item.indexes.isEmpty) return false;
    if (_seats[item.indexes.first].status != SeatStatus.selected) return false;
    return toggleSeat(item.indexes.first);
  }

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
    // Ghế bị làm mờ (không khớp bộ lọc) không chọn THÊM được; nhưng ghế đang chọn
    // dù bị mờ vẫn bỏ chọn được.
    if (seat.status != SeatStatus.selected && !_match[index]) return false;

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
    _recomputeMatch();
    notifyListeners();
    return true;
  }
}
