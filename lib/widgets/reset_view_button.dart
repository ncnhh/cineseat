import 'package:flutter/material.dart';

import '../theme/cinema_palette.dart';

class ResetViewButton extends StatelessWidget {
  const ResetViewButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CinemaPalette.surfaceHigh,
      shape: const CircleBorder(side: BorderSide(color: CinemaPalette.outline)),
      child: IconButton(
        tooltip: 'Reset View',
        onPressed: onPressed,
        icon: const Icon(
          Icons.center_focus_strong_rounded,
          size: 20,
          color: CinemaPalette.gold,
        ),
      ),
    );
  }
}
