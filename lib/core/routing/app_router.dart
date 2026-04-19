import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/overview/presentation/pages/overview_page.dart';
import '../../features/transactions/presentation/pages/transactions_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/budget/presentation/pages/budget_page.dart';
import '../widgets/dashboard_layout.dart';

abstract class AppRoutes {
  static const overview = '/overview';
  static const transactions = '/transactions';
  static const analytics = '/analytics';
  static const categories = '/categories';
  static const budget = '/budget';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.overview,
  debugLogDiagnostics: false,
  routes: [
    ShellRoute(
      builder: (context, state, child) => DashboardLayout(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.overview,
          pageBuilder: (context, state) => _buildPage(
            state,
            const OverviewPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.transactions,
          pageBuilder: (context, state) => _buildPage(
            state,
            const TransactionsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.analytics,
          pageBuilder: (context, state) => _buildPage(
            state,
            const AnalyticsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.categories,
          pageBuilder: (context, state) => _buildPage(
            state,
            const CategoriesPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.budget,
          pageBuilder: (context, state) => _buildPage(
            state,
            const BudgetPage(),
          ),
        ),
      ],
    ),
  ],
  redirect: (context, state) {
    if (state.uri.toString() == '/') return AppRoutes.overview;
    return null;
  },
);

CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
        child: child,
      );
    },
  );
}
