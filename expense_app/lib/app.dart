import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'screens/shell/main_shell.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/expense_list/expense_list_screen.dart';
import 'screens/expense_form/expense_form_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/budget/budget_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'core/theme/app_theme.dart';
import 'providers/settings_providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final _router = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (_, __) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/expenses',
          builder: (_, __) => const ExpenseListScreen(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (_, __) => const ExpenseFormScreen(),
            ),
            GoRoute(
              path: ':id',
              builder: (_, state) =>
                  ExpenseFormScreen(expenseId: state.pathParameters['id']),
            ),
          ],
        ),
        GoRoute(
          path: '/analytics',
          builder: (_, __) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/budget',
          builder: (_, __) => const BudgetScreen(),
        ),
        GoRoute(
          path: '/categories',
          builder: (_, __) => const CategoriesScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: '支出管理アプリ',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
