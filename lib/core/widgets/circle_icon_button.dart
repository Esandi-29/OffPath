import 'package:material_ui/material_ui.dart';

/// Round icon button used for back and close actions across the app,
/// so every screen's top-left button looks the same.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip; // also read out by screen readers
  final VoidCallback onPressed;

  /// Defaults to the page surface; forms pass a grey fill instead.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: backgroundColor ?? scheme.surface,
          foregroundColor: scheme.onSurface,
        ),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }
}