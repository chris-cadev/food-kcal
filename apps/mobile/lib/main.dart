import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/log/log_sheet.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// App entry. Deep links: app://log/scan, app://log/text, app://fridge/photo.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // No .env: local-only mock mode.
  }
  // E2E (debug only): force the semantics tree so Maestro/UIAutomator can
  // see texts on device. Release builds are untouched.
  if (kDebugMode) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(const ProviderScope(child: FoodKcalApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(
      path: '/log/scan',
      builder: (_, _) => const Scaffold(body: Center(child: LogSheet())),
    ),
    GoRoute(
      path: '/log/text',
      builder: (_, _) => const Scaffold(body: Center(child: LogSheet())),
    ),
    GoRoute(
      path: '/fridge/photo',
      builder: (_, _) =>
          const Scaffold(body: Center(child: Text('Fridge'))),
    ),
  ],
);

class FoodKcalApp extends StatelessWidget {
  const FoodKcalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Food Kcal',
      theme: AppTheme.light(),
      routerConfig: _router,
    );
  }
}
