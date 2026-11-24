import 'package:flutter/material.dart';

import '../models/seat_type.dart';

/// Hình học dùng để VẼ một ghế (khác với Rect ô lưới dùng để hit-test).
/// Tính một lần khi khởi tạo painter, không tạo lại trong paint().
class SeatShape {
  const SeatShape._({
    required this.back,
    required this.body,
    this.armLeft,
    this.armRight,
  });

  final RRect back;
  final RRect body;
  final RRect? armLeft;
  final RRect? armRight;

  Offset get markCenter => body.outerRect.center;
  double get markRadius {
    final r = body.outerRect;
    return (r.width < r.height ? r.width : r.height) * 0.22;
  }

  /// [cell] là ô lưới 26x26 của ghế.
  /// Couple: mỗi nửa được nới [halfGap] về phía ghế bạn đời để hai ghế liền
  /// thành một sofa, ô lưới (hit-test) vẫn giữ nguyên.
  factory SeatShape.from(
    Rect cell,
    SeatType type, {
    bool isLeftHalf = true,
    double halfGap = 3,
  }) {
    final l = cell.left;
    final t = cell.top;
    final r = cell.right;
    final b = cell.bottom;

    switch (type) {
      case SeatType.standard:
        return SeatShape._(
          back: RRect.fromRectAndRadius(
              Rect.fromLTRB(l + 2, t, r - 2, t + 9), const Radius.circular(4)),
          body: RRect.fromRectAndRadius(
              Rect.fromLTRB(l, t + 7, r, b), const Radius.circular(5)),
        );
      case SeatType.vip:
        return SeatShape._(
          back: RRect.fromRectAndRadius(
              Rect.fromLTRB(l + 3, t, r - 3, t + 11), const Radius.circular(5)),
          body: RRect.fromRectAndRadius(
              Rect.fromLTRB(l + 3, t + 9, r - 3, b), const Radius.circular(5)),
          armLeft: RRect.fromRectAndRadius(
              Rect.fromLTRB(l, t + 11, l + 4, b), const Radius.circular(2)),
          armRight: RRect.fromRectAndRadius(
              Rect.fromLTRB(r - 4, t + 11, r, b), const Radius.circular(2)),
        );
      case SeatType.couple:
        final ext = isLeftHalf
            ? Rect.fromLTRB(l, t, r + halfGap, b)
            : Rect.fromLTRB(l - halfGap, t, r, b);
        const outer = Radius.circular(5);
        return SeatShape._(
          back: isLeftHalf
              ? RRect.fromRectAndCorners(
                  Rect.fromLTRB(ext.left + 2, t, ext.right, t + 10),
                  topLeft: const Radius.circular(4))
              : RRect.fromRectAndCorners(
                  Rect.fromLTRB(ext.left, t, ext.right - 2, t + 10),
                  topRight: const Radius.circular(4)),
          body: RRect.fromRectAndCorners(
            Rect.fromLTRB(ext.left, t + 8, ext.right, b),
            topLeft: isLeftHalf ? outer : Radius.zero,
            bottomLeft: isLeftHalf ? outer : Radius.zero,
            topRight: isLeftHalf ? Radius.zero : outer,
            bottomRight: isLeftHalf ? Radius.zero : outer,
          ),
        );
    }
  }
}
