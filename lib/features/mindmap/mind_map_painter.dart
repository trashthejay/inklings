import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/database/app_database.dart';

class MindMapPainter extends CustomPainter {
  const MindMapPainter({
    required this.positions,
    required this.connections,
    required this.selectedNoteId,
    required this.filterMinStrength,
    required this.isDark,
  });

  final Map<int, (double, double)> positions;
  final List<Connection> connections;
  final int? selectedNoteId;
  final double filterMinStrength;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    for (final conn in connections) {
      if (conn.strength < filterMinStrength) continue;

      final posA = positions[conn.noteIdA];
      final posB = positions[conn.noteIdB];
      if (posA == null || posB == null) continue;

      final (ax, ay) = posA;
      final (bx, by) = posB;

      final isConnectedToSelected = selectedNoteId != null &&
          (conn.noteIdA == selectedNoteId || conn.noteIdB == selectedNoteId);

      double opacity = 1.0;
      if (selectedNoteId != null && !isConnectedToSelected) {
        opacity = 0.15;
      }

      final Paint paint = Paint()..strokeCap = StrokeCap.round;

      if (conn.strength < 0.4) {
        // Weak: dashed, separator at 40% opacity.
        final separatorColor =
            isDark ? AppColors.darkSeparator : AppColors.separator;
        paint
          ..color = separatorColor.withValues(alpha: 0.4 * opacity)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        _drawDashedLine(canvas, Offset(ax, ay), Offset(bx, by), paint);
      } else if (conn.strength < 0.7) {
        // Medium: solid, secondaryLabel at 70% opacity.
        final labelColor =
            isDark ? AppColors.darkSecondaryLabel : AppColors.secondaryLabel;
        paint
          ..color = labelColor.withValues(alpha: 0.7 * opacity)
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(ax, ay), Offset(bx, by), paint);
      } else {
        // Strong: solid, accent at 80% opacity.
        final accentColor = isDark ? AppColors.darkAccent : AppColors.accent;
        paint
          ..color = accentColor.withValues(alpha: 0.8 * opacity)
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(ax, ay), Offset(bx, by), paint);
      }
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashLength = 4.0;
    const gapLength = 4.0;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final totalLength = (dx * dx + dy * dy) == 0
        ? 0.0
        : (dx * dx + dy * dy) < 0
            ? 0.0
            : _sqrt(dx * dx + dy * dy);
    if (totalLength == 0) return;

    final unitX = dx / totalLength;
    final unitY = dy / totalLength;

    double traveled = 0;
    bool drawing = true;

    while (traveled < totalLength) {
      final segLen = drawing ? dashLength : gapLength;
      final end_ = traveled + segLen;
      final clampedEnd = end_ > totalLength ? totalLength : end_;

      if (drawing) {
        canvas.drawLine(
          Offset(start.dx + unitX * traveled, start.dy + unitY * traveled),
          Offset(start.dx + unitX * clampedEnd, start.dy + unitY * clampedEnd),
          paint,
        );
      }

      traveled = end_;
      drawing = !drawing;
    }
  }

  double _sqrt(double v) {
    if (v <= 0) return 0;
    double x = v;
    double prev = 0;
    while ((x - prev).abs() > 0.001) {
      prev = x;
      x = (x + v / x) / 2;
    }
    return x;
  }

  @override
  bool shouldRepaint(MindMapPainter old) =>
      old.positions != positions ||
      old.connections != connections ||
      old.selectedNoteId != selectedNoteId ||
      old.filterMinStrength != filterMinStrength ||
      old.isDark != isDark;
}
