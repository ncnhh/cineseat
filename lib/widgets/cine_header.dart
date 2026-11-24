import 'package:flutter/material.dart';

import '../theme/cinema_palette.dart';

class CineHeader extends StatelessWidget {
  const CineHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                colors: [Color(0xFFF3D391), CinemaPalette.gold],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.event_seat_rounded,
                size: 18, color: Color(0xFF14151E)),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'CINESEAT',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: CinemaPalette.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CinemaPalette.outline),
            ),
            child: const Text(
              'Chọn ghế',
              style: TextStyle(fontSize: 12, color: CinemaPalette.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
