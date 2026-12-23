import 'package:flutter/material.dart';

/// The filled, rounded square behind an icon at the start of a row.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.size = 44, this.color, this.iconColor});

  final IconData icon;
  final double size;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon,
        size: size * 0.54,
        color: iconColor ?? colorScheme.onPrimaryContainer,
      ),
    );
  }
}

/// A round button on a card-colored disc, used in the top bar.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        fixedSize: const Size.square(48),
      ),
      icon: Icon(icon, size: 24),
    );
  }
}
