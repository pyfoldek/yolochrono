import 'dart:math';

import 'package:clock_app/icons/flux_icons.dart';
import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/types/setting.dart';
import 'package:clock_app/theme/types/theme_extension.dart';
import 'package:clock_app/theme/logic/yolo_paints.dart';
import 'package:flutter/material.dart';

enum FabPosition { bottomLeft, bottomRight }

class FAB extends StatefulWidget {
  const FAB({
    super.key,
    this.onPressed,
    this.icon = FluxIcons.add,
    this.index = 0,
    this.bottomPadding = 0,
    this.size = 1,
    this.position = FabPosition.bottomRight,
    this.label,
  });

  final String? label;

  final VoidCallback? onPressed;
  final IconData icon;
  final int index;
  final double bottomPadding;
  final double size;
  final FabPosition position;

  @override
  State<FAB> createState() => _FABState();
}

class _FABState extends State<FAB> {
  late Setting _leftHandedMode;

  void update(value) {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    _leftHandedMode =
        appSettings.getGroup("Accessibility").getSetting("Left Handed Mode");
    _leftHandedMode.addListener(update);
  }

  @override
  void dispose() {
    _leftHandedMode.removeListener(update);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;
    ThemeSettingExtension themeSettings =
        theme.extension<ThemeSettingExtension>()!;

    final position = _leftHandedMode.value
        ? widget.position == FabPosition.bottomRight
            ? FabPosition.bottomLeft
            : FabPosition.bottomRight
        : widget.position;

    // The body reaches under the floating navigation bar, which reports its
    // height as bottom padding.
    final double bottomPadding = widget.bottomPadding +
        MediaQuery.paddingOf(context).bottom +
        (themeSettings.useMaterialStyle ? 12 : 0);
    final double iconSize = 24 + 8 * (widget.size - 1);
    final double extent = iconSize + 38;
    final double offset = 16 + widget.index * (extent + 10);

    return Positioned(
      bottom: bottomPadding,
      right: position == FabPosition.bottomRight
          ? offset
          : null,
      left: position == FabPosition.bottomLeft
          ? offset
          : null,
      child: Material(
        color: colorScheme.primary,
        elevation: YoloPaints.material ? 3 : 0,
        shadowColor: colorScheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
              min(theme.extension<ThemeStyleExtension>()!.borderRadius,
                  extent * 0.36)),
          side: YoloPaints.side(theme.brightness),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          child: SizedBox.square(
            dimension: extent,
            child: Icon(
              widget.icon,
              color: colorScheme.onPrimary,
              size: iconSize,
              semanticLabel: widget.label,
            ),
          ),
        ),
      ),
    );
  }
}
