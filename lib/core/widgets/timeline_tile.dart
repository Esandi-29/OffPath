import 'package:material_ui/material_ui.dart';

import '../theme/offpath_colors.dart';

/// One row of the itinerary timeline: a time on the left, a lime rail with
/// a dot in the middle, and any content (a card) on the right.
/// The rail joins up with the rows above and below it, so a column of
/// tiles reads as one continuous line.
class TimelineTile extends StatelessWidget {
  const TimelineTile({
    super.key,
    required this.timeLabel,
    required this.isFirst,
    required this.isLast,
    required this.child,
    this.highlighted = false,
  });

  final String timeLabel; // "5:00 AM", or "" for no time
  final bool isFirst; // no line above the dot
  final bool isLast; // no line below the dot
  final bool highlighted; // filled dot, e.g. the next activity today
  final Widget child;

  static const _dotSize = 18.0;
  static const _dotTop = 20.0; // lines the dot up with the card's title
  static const _lineWidth = 3.0;

  @override
  Widget build(BuildContext context) {
    final lime = context.offPath.adventure;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    // IntrinsicHeight makes the rail exactly as tall as the card beside it.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 72,
            child: Padding(
              padding: const EdgeInsets.only(top: _dotTop - 1, right: 8),
              child: Text(
                timeLabel.isEmpty ? '–' : timeLabel,
                textAlign: TextAlign.right,
                style: text.labelLarge?.copyWith(
                  color: timeLabel.isEmpty
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: _lineWidth,
                  height: _dotTop,
                  color: isFirst ? Colors.transparent : lime,
                ),
                Container(
                  width: _dotSize,
                  height: _dotSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: highlighted ? lime : scheme.surface,
                    border: Border.all(color: lime, width: 3),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: _lineWidth,
                    color: isLast ? Colors.transparent : lime,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}