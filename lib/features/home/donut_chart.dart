import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Ring chart of category shares with the total in the middle
/// (UI-SPEC §3A). Drawn by hand: no chart package needed.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.segments, required this.centerText, this.size = 220});

  /// (value, colour) per segment; values are relative.
  final List<(int, Color)> segments;
  final String centerText;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: centerText,
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DonutPainter(segments),
          child: Center(
            // Shrinks long totals so they never cross the ring.
            child: SizedBox(
              width: size * (1 - 2 * 0.22) * 0.85,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  centerText,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, color: AppPalette.of(context).text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments);
  final List<(int, Color)> segments;

  static const _gap = 2 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.shortestSide * 0.22;
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final total = segments.fold<int>(0, (a, s) => a + s.$1.abs());
    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = const Color(0xFFB7C4BF));
      return;
    }
    var start = -math.pi / 2;
    final many = segments.length > 1;
    for (final (value, color) in segments) {
      final sweep = 2 * math.pi * value.abs() / total;
      final drawn = many ? math.max(0.0, sweep - _gap) : sweep;
      canvas.drawArc(rect, start + (many ? _gap / 2 : 0), drawn, false, paint..color = color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.segments != segments;
}
