import 'package:clock_app/navigation/types/tab.dart';
import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:flutter/material.dart' hide Tab;

/// A floating pill the content scrolls under, with one highlight that slides
/// between the tabs.
class YoloNavBar extends StatelessWidget {
  const YoloNavBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const double height = 66;

  final List<Tab> tabs;
  final int selectedIndex;
  final void Function(int) onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final double inset = MediaQuery.viewPaddingOf(context).bottom;
    final BorderRadius radius = BorderRadius.circular(height / 2);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.background.withOpacity(0),
            colorScheme.background,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 10, 12, 8 + inset),
        child: Material(
          color: YoloPaints.material
              ? colorScheme.surfaceContainerHigh
              : YoloPaints.dock,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: YoloPaints.side(theme.brightness),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional(
                      -1 + 2 * selectedIndex / (tabs.length - 1), 0),
                  child: FractionallySizedBox(
                    widthFactor: 1 / tabs.length,
                    heightFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: YoloPaints.material
                              ? colorScheme.primaryContainer
                              : Colors.white,
                          borderRadius: radius,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < tabs.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: i == selectedIndex,
                          button: true,
                          child: InkWell(
                            borderRadius: radius,
                            onTap: () => onSelected(i),
                            child: _NavItem(
                              tab: tabs[i],
                              color: i == selectedIndex
                                  ? YoloPaints.material
                                      ? colorScheme.onPrimaryContainer
                                      : YoloPaints.ink
                                  : YoloPaints.material
                                      ? colorScheme.onSurfaceVariant
                                      : Colors.white,
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.color, this.style});

  final Tab tab;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(tab.icon, size: 24, color: color),
          const SizedBox(height: 3),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(tab.title,
                  maxLines: 1, style: style?.copyWith(color: color)),
            ),
          ),
        ],
      ),
    );
  }
}
