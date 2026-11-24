import 'package:flutter/material.dart';

import '../painters/seat_map_painter.dart';

/// Bề mặt Canvas duy nhất chứa toàn bộ sơ đồ ghế.
class SeatMapView extends StatelessWidget {
  const SeatMapView({super.key, required this.painter});

  final SeatMapPainter painter;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sơ đồ phòng chiếu',
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: CustomPaint(painter: painter, isComplex: true),
        ),
      ),
    );
  }
}
