import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// One coloured piece of a bar (a stacked bar has several).
class BarSegment {
  const BarSegment(this.value, this.color);
  final int value;
  final Color color;
}

/// All bars of one x position: ЗАГАЛЬНІ = up to three single-segment bars,
/// ВИТРАТИ/ДОХІД = one stacked bar.
class BarGroup {
  const BarGroup({
    required this.label,
    this.sublabel,
    required this.bars,
    required this.semanticsLabel,
  });

  final String label;
  final String? sublabel;
  final List<List<BarSegment>> bars;

  /// `<label>: <amounts>`; empty for a group without data (no semantics node).
  final String semanticsLabel;
}

/// Hand-drawn bar chart; tapping a group reports its index.
class BarChart extends StatelessWidget {
  const BarChart({super.key, required this.groups, required this.selected, required this.onSelect, this.height = 220});

  final List<BarGroup> groups;
  final int? selected;
  final ValueChanged<int> onSelect;
  final double height;

  @override
  Widget build(BuildContext context) {
    var maxValue = 1;
    for (final g in groups) {
      for (final b in g.bars) {
        final sum = b.fold(0, (a, s) => a + s.value);
        if (sum > maxValue) maxValue = sum;
      }
    }
    return SizedBox(
      height: height,
      child: Row(children: [
        for (var i = 0; i < groups.length; i++)
          Expanded(child: _Group(group: groups[i], maxValue: maxValue, selected: selected == i, onTap: () => onSelect(i))),
      ]),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.group, required this.maxValue, required this.selected, required this.onTap});
  final BarGroup group;
  final int maxValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final body = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 1),
        color: selected ? AppColors.primary.withValues(alpha: 0.10) : null,
        child: Column(children: [
          Expanded(child: CustomPaint(size: Size.infinite, painter: _GroupPainter(group.bars, maxValue))),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(group.label, style: TextStyle(fontSize: 13, color: AppPalette.of(context).text)),
          ),
          SizedBox(
            height: 16,
            child: group.sublabel == null
                ? null
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(group.sublabel!, style: TextStyle(fontSize: 11, color: AppPalette.of(context).textSecondary)),
                  ),
          ),
        ]),
      ),
    );
    if (group.semanticsLabel.isEmpty) return body;
    return Semantics(label: group.semanticsLabel, button: true, excludeSemantics: true, onTap: onTap, child: body);
  }
}

class _GroupPainter extends CustomPainter {
  _GroupPainter(this.bars, this.maxValue);
  final List<List<BarSegment>> bars;
  final int maxValue;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final slot = size.width / bars.length;
    final barW = (slot * 0.8).clamp(2.0, 28.0);
    for (var i = 0; i < bars.length; i++) {
      final x = slot * i + (slot - barW) / 2;
      var bottom = size.height;
      for (final s in bars[i]) {
        if (s.value <= 0) continue;
        final h = size.height * s.value / maxValue;
        final top = bottom - (h < 1 ? 1 : h);
        canvas.drawRect(Rect.fromLTRB(x, top, x + barW, bottom), Paint()..color = s.color);
        bottom = top;
      }
    }
  }

  @override
  bool shouldRepaint(_GroupPainter old) => old.maxValue != maxValue || old.bars != bars;
}
