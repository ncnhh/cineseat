import 'package:flutter/material.dart';

import '../data/ticket_prices.dart';
import '../models/seat_status.dart';
import '../models/seat_type.dart';
import '../theme/cinema_palette.dart';
import '../utils/money_format.dart';
import 'seat_glyph.dart';

/// Bảng chú thích: loại ghế (kèm giá) và trạng thái ghế.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CinemaPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CinemaPalette.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Title('Loại ghế'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final t in SeatType.values)
                _Item(
                  glyph: SeatGlyph(
                    type: t,
                    status: SeatStatus.available,
                    pair: t == SeatType.couple,
                  ),
                  label: t == SeatType.couple
                      ? '${t.label} · ${formatVnd(TicketPrices.of(t))}/ghế'
                      : '${t.label} · ${formatVnd(TicketPrices.of(t))}',
                ),
            ],
          ),
          const SizedBox(height: 12),
          const _Title('Trạng thái'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final s in SeatStatus.values)
                _Item(
                  glyph: SeatGlyph(type: SeatType.standard, status: s),
                  label: s.label,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w700,
          color: CinemaPalette.textSecondary,
        ),
      );
}

class _Item extends StatelessWidget {
  const _Item({required this.glyph, required this.label});

  final Widget glyph;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        glyph,
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12, color: CinemaPalette.textPrimary),
          ),
        ),
      ],
    );
  }
}
