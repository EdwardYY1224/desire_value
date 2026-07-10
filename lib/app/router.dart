import 'package:desire_value/features/calculator/presentation/calculator_screen.dart';
import 'package:desire_value/features/calculator/presentation/detail_chart_screen.dart';
import 'package:desire_value/features/cooldown/presentation/cooldown_screen.dart';
import 'package:desire_value/features/history/presentation/history_screen.dart';
import 'package:desire_value/features/settings/presentation/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const CalculatorScreen()),
      GoRoute(
        path: '/details',
        builder: (context, state) => const DetailChartScreen(),
      ),
      GoRoute(
        path: '/cooldown',
        builder: (context, state) => const CooldownScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
