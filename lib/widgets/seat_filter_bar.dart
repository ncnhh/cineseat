import 'package:flutter/material.dart';

import '../controllers/seating_controller.dart';
import '../models/seat_status.dart';
import '../models/seat_type.dart';
import '../theme/cinema_palette.dart';

/// Thanh tìm kiếm mã ghế + nút mở bảng lọc. Chiều cao CỐ ĐỊNH ([height]) để
/// không làm Canvas đổi kích thước.
class SeatFilterBar extends StatelessWidget {
  const SeatFilterBar({
    super.key,
    required this.seating,
    required this.searchController,
    required this.onQueryChanged,
    required this.onClearQuery,
    required this.onOpenFilters,
  });

  static const double height = 44;

  final SeatingController seating;
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;
  final VoidCallback onOpenFilters;

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: searchController,
              builder: (context, value, _) => TextField(
                key: const Key('search-field'),
                controller: searchController,
                onChanged: onQueryChanged,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.characters,
                cursorColor: CinemaPalette.gold,
                style: const TextStyle(
                    fontSize: 14, color: CinemaPalette.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: CinemaPalette.surface,
                  hintText: 'Tìm ghế: A01, b5, H12…',
                  hintStyle: const TextStyle(
                      fontSize: 13, color: CinemaPalette.textSecondary),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20, color: CinemaPalette.textSecondary),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 38, minHeight: 36),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          key: const Key('search-clear'),
                          tooltip: 'Xóa tìm kiếm',
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          color: CinemaPalette.textSecondary,
                          onPressed: onClearQuery,
                        ),
                  suffixIconConstraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  enabledBorder: _border(CinemaPalette.outline),
                  focusedBorder: _border(CinemaPalette.gold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ListenableBuilder(
            listenable: seating,
            builder: (context, _) {
              final count =
                  seating.filter.types.length + seating.filter.statuses.length;
              return InkWell(
                key: const Key('filter-button'),
                borderRadius: BorderRadius.circular(14),
                onTap: onOpenFilters,
                child: Container(
                  width: height,
                  height: height,
                  decoration: BoxDecoration(
                    color: count > 0
                        ? CinemaPalette.gold.withAlpha(40)
                        : CinemaPalette.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          count > 0 ? CinemaPalette.gold : CinemaPalette.outline,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.tune_rounded,
                          size: 20,
                          color: count > 0
                              ? CinemaPalette.gold
                              : CinemaPalette.textSecondary),
                      if (count > 0)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: CinemaPalette.gold,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF14151E),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Bảng chọn bộ lọc (loại ghế, trạng thái). Bấm chip là áp dụng ngay.
Future<void> showSeatFilterSheet(
  BuildContext context, {
  required SeatingController seating,
  required VoidCallback onClearAll,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: CinemaPalette.surfaceHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _FilterSheet(
      seating: seating,
      onClearAll: onClearAll,
    ),
  );
}

class _FilterSheet extends StatelessWidget {
  const _FilterSheet({required this.seating, required this.onClearAll});

  final SeatingController seating;
  final VoidCallback onClearAll;

  Widget _chip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      key: key,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: true,
      checkmarkColor: CinemaPalette.gold,
      backgroundColor: CinemaPalette.surface,
      selectedColor: CinemaPalette.gold.withAlpha(45),
      side: BorderSide(
        color: selected ? CinemaPalette.gold : CinemaPalette.outline,
      ),
      labelStyle: TextStyle(
        fontSize: 13,
        color: selected ? CinemaPalette.gold : CinemaPalette.textPrimary,
      ),
    );
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
            color: CinemaPalette.textSecondary,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: ListenableBuilder(
          listenable: seating,
          builder: (context, _) {
            final f = seating.filter;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lọc ghế',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: CinemaPalette.textPrimary,
                  ),
                ),
                _title('Loại ghế'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in SeatType.values)
                      _chip(
                        key: Key('filter-type-${t.name}'),
                        label: t.label,
                        selected: f.types.contains(t),
                        onTap: () => seating.setFilter(f.toggleType(t)),
                      ),
                  ],
                ),
                _title('Trạng thái'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in SeatStatus.values)
                      _chip(
                        key: Key('filter-status-${s.name}'),
                        label: s.label,
                        selected: f.statuses.contains(s),
                        onTap: () => seating.setFilter(f.toggleStatus(s)),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton(
                      key: const Key('filter-sheet-clear'),
                      onPressed: f.isActive ? onClearAll : null,
                      child: const Text('Xóa lọc'),
                    ),
                    const Spacer(),
                    FilledButton(
                      key: const Key('filter-sheet-done'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Xem ${seating.matchCount} ghế',
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
