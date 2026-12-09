import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/core/theme/app_theme.dart';
import 'package:travelapp/core/widgets/app_shell.dart';
import 'package:travelapp/features/auth/screens/login_screen.dart';
import 'package:travelapp/features/settings/screens/about_screen.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

class TravelApp extends StatelessWidget {
  const TravelApp({super.key, required this.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return MaterialApp(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      initialRoute: initialRoute,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.catalogue: (_) => const AppShell(),
        AppRoutes.collection: (_) => const AppShell(initialIndex: 1),
        AppRoutes.settings: (_) => const AppShell(initialIndex: 2),
        AppRoutes.about: (_) => const AboutScreen(),
      },
    );
  }
}
