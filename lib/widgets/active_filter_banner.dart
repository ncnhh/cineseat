import 'package:flutter/material.dart';

import '../controllers/seating_controller.dart';
import '../theme/cinema_palette.dart';

/// Hiển thị ĐIỀU KIỆN ĐANG ÁP DỤNG (mỗi điều kiện là một chip có nút xóa), nút
/// "Xóa tất cả" và KẾT QUẢ (số ghế phù hợp hoặc thông báo không có kết quả).
/// Không có điều kiện nào -> không chiếm chỗ. Đặt chồng lên Canvas nên không
/// làm Canvas đổi kích thước.
class ActiveFilterBanner extends StatelessWidget {
  const ActiveFilterBanner({
    super.key,
    required this.seating,
    required this.onClearQuery,
    required this.onClearAll,
  });

  final SeatingController seating;
  final VoidCallback onClearQuery;
  final VoidCallback onClearAll;

  Widget _chip(Key key, String label, VoidCallback onDeleted) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Chip(
          key: key,
          label: Text(label),
          onDeleted: onDeleted,
          deleteIconColor: CinemaPalette.textSecondary,
          deleteButtonTooltipMessage: 'Xóa điều kiện: $label',
          visualDensity: VisualDensity.compact,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: CinemaPalette.surfaceHigh,
          side: const BorderSide(color: CinemaPalette.gold),
          labelStyle:
              const TextStyle(fontSize: 12, color: CinemaPalette.textPrimary),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: seating,
      builder: (context, _) {
        final f = seating.filter;
        if (!f.isActive) return const SizedBox.shrink();
        final matches = seating.matchCount;

        return Container(
          padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
          decoration: BoxDecoration(
            color: const Color(0xE6101119),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CinemaPalette.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (f.hasQuery)
                            _chip(const Key('chip-query'),
                                'Mã: ${f.query.trim().toUpperCase()}',
                                onClearQuery),
                          for (final t in f.types)
                            _chip(Key('chip-type-${t.name}'), t.label,
                                () => seating.setFilter(f.toggleType(t))),
                          for (final s in f.statuses)
                            _chip(Key('chip-status-${s.name}'), s.label,
                                () => seating.setFilter(f.toggleStatus(s))),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('chip-clear-all'),
                    onPressed: onClearAll,
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Text('Xóa tất cả',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              if (matches == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 2, bottom: 2),
                  child: Text(
                    'Không có ghế phù hợp với điều kiện đang áp dụng.',
                    key: Key('filter-empty-message'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: CinemaPalette.lockedBorder,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 2),
                  child: Text(
                    '$matches ghế phù hợp',
                    key: const Key('filter-result-count'),
                    style: const TextStyle(
                      fontSize: 12,
                      color: CinemaPalette.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
