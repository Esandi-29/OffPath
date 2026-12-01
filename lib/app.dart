import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/offline_banner.dart';

/// The root widget: themes + router, with the offline banner around every screen.
class OffPathApp extends ConsumerWidget {
  const OffPathApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'OffPath',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      // builder wraps every page the router shows, so the banner is
      // on tabs, pushed pages and forms alike.
      builder: (context, child) => OfflineBanner(child: child!),
    );
  }
}