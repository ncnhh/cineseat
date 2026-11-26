import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/seating_controller.dart';
import '../models/seat_type.dart';
import '../models/selection_item.dart';
import '../theme/cinema_palette.dart';
import '../utils/money_format.dart';

/// Expandable Bottom Sheet: danh sách ghế đã chọn.
///
/// - Thu gọn: chiều cao CỐ ĐỊNH ([collapsedHeight]), nên chọn ghế không làm
///   Canvas đổi kích thước hay dịch chỗ.
/// - Mở rộng: cao tối đa ~55% vùng cha, danh sách cuộn được, KHÔNG che hết Canvas.
/// - Chạm một dòng: định vị ghế trên Canvas. Bấm X: bỏ chọn (Canvas cập nhật ngay).
///
/// Widget này chỉ đọc [SeatingController]; cờ mở/đóng nằm ở [expanded] (do màn hình
/// sở hữu) để xoay màn hình không làm mất trạng thái.
/// Phải đặt trong Positioned.fill / Stack để có chỗ mở rộng lên trên.
class SelectionSheet extends StatelessWidget {
  const SelectionSheet({
    super.key,
    required this.controller,
    required this.expanded,
    required this.onLocate,
  });

  static const double collapsedHeight = 68;

  final SeatingController controller;
  final ValueNotifier<bool> expanded;
  final ValueChanged<SelectionItem> onLocate;

  static Color _accent(SeatType t) => switch (t) {
        SeatType.standard => CinemaPalette.standardAccent,
        SeatType.vip => CinemaPalette.vipAccent,
        SeatType.couple => CinemaPalette.coupleAccent,
      };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final maxOpen = math.max(
          collapsedHeight,
          math.min(c.maxHeight * 0.55, 380.0),
        );
        return Align(
          alignment: Alignment.bottomCenter,
          child: ListenableBuilder(
            listenable: Listenable.merge([controller, expanded]),
            builder: (context, _) {
              final items = controller.selectionItems;
              final open = expanded.value && items.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: open ? maxOpen : collapsedHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: CinemaPalette.surfaceHigh,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: CinemaPalette.outline),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    children: [
                      _header(items, open),
                      if (open) Expanded(child: _list(items)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _toggle(List<SelectionItem> items) {
    if (items.isEmpty) return;
    expanded.value = !expanded.value;
  }

  Widget _header(List<SelectionItem> items, bool open) {
    final seatCount = items.fold<int>(0, (n, i) => n + i.seatIds.length);
    return GestureDetector(
      key: const Key('sheet-toggle'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(items),
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (items.isEmpty) return;
        if (v < -200) expanded.value = true;
        if (v > 200) expanded.value = false;
      },
      child: SizedBox(
        height: collapsedHeight - 2, // trừ viền 1px mỗi bên
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CinemaPalette.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          seatCount == 0
                              ? 'Chưa chọn ghế'
                              : '$seatCount ghế đã chọn',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: CinemaPalette.textPrimary,
                          ),
                        ),
                        if (items.isNotEmpty && !open)
                          Text(
                            items.map((i) => i.label).join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: CinemaPalette.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Tạm tính',
                        style: TextStyle(
                          fontSize: 11,
                          color: CinemaPalette.textSecondary,
                        ),
                      ),
                      Text(
                        formatVnd(controller.totalPrice),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: CinemaPalette.gold,
                        ),
                      ),
                    ],
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(width: 4),
                    Icon(
                      open
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_up_rounded,
                      color: CinemaPalette.textSecondary,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(List<SelectionItem> items) {
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: items.length,
      separatorBuilder: (_, __) =>
          const Divider(height: 1, color: CinemaPalette.outline),
      itemBuilder: (context, i) {
        final item = items[i];
        return InkWell(
          key: Key('locate-${item.key}'),
          onTap: () => onLocate(item),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _accent(item.type),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: CinemaPalette.textPrimary,
                          ),
                        ),
                        Text(
                          '${item.type.label}${item.isPair ? ' · cặp' : ''}'
                          ' · ${formatVnd(item.price)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: CinemaPalette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  key: Key('remove-${item.key}'),
                  tooltip: 'Bỏ chọn ${item.label}',
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: CinemaPalette.textSecondary,
                  onPressed: () => controller.removeItem(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
