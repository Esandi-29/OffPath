import 'package:material_ui/material_ui.dart';

/// The OffPath logo (mountains + wordmark). Dark ink in light mode and
/// white in dark mode, so it always contrasts with the background.
class OffPathLogo extends StatelessWidget {
  const OffPathLogo({super.key, this.width = 180});

  final double width;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      dark ? 'assets/images/logo_white.png' : 'assets/images/logo.png',
      width: width,
      semanticLabel: 'OffPath', // read out by screen readers
    );
  }
}