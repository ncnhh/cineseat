import 'package:flutter/material.dart';

import '../controllers/seating_controller.dart';
import '../theme/cinema_palette.dart';
import '../utils/money_format.dart';

/// Thanh tóm tắt tạm thời (Milestone 3). Sẽ được thay bằng Expandable
/// Bottom Sheet ở Milestone 6.
class SelectionSummaryBar extends StatelessWidget {
  const SelectionSummaryBar({super.key, required this.controller});

  final SeatingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selected = controller.selectedSeats;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: CinemaPalette.surfaceHigh,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CinemaPalette.outline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected.isEmpty
                          ? 'Chưa chọn ghế'
                          : '${selected.length} ghế đã chọn',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: CinemaPalette.textPrimary,
                      ),
                    ),
                    if (selected.isNotEmpty)
                      Text(
                        selected.map((s) => s.id).join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: CinemaPalette.textSecondary),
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
                        fontSize: 11, color: CinemaPalette.textSecondary),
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
            ],
          ),
        );
      },
    );
  }
}
