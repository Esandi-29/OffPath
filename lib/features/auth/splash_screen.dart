import 'package:material_ui/material_ui.dart';

import '../../core/widgets/offpath_logo.dart';

/// Shown briefly at start-up while Firebase restores the signed-in user.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OffPathLogo(width: 200),
            SizedBox(height: 32),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}