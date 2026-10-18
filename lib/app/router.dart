import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/budgets/presentation/budgets_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/accounts/presentation/accounts_screen.dart';
import '../features/cards/presentation/cards_screen.dart';
import '../features/charts/presentation/charts_screen.dart';
import '../features/categories/presentation/categories_screen.dart';
import '../features/more/presentation/more_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/savings/presentation/savings_plan_screen.dart';
import '../features/savings/presentation/savings_screen.dart';
import '../features/scheduled/presentation/scheduled_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';
import 'app_shell.dart';

const _authPaths = {'/login', '/register', '/forgot-password'};

/// Decide a dónde ir según la sesión (guardas de ruta, como `ProtectedRoute`
/// en la web). Pública para poder probarla sin montar la app.
String? sessionRedirect(SessionState session, String location) {
  final onAuthPage = _authPaths.contains(location);
  return switch (session) {
    SessionLoading() => location == '/splash' ? null : '/splash',
    SignedOut() => onAuthPage ? null : '/login',
    SignedIn() => (onAuthPage || location == '/splash') ? '/' : null,
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  // Avisa al router cada vez que cambia la sesión para reevaluar `redirect`.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => sessionRedirect(
      ref.read(sessionControllerProvider),
      state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const DashboardScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (_, _) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/budgets',
                builder: (_, _) => const BudgetsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (_, _) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'categories',
                    builder: (_, _) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'accounts',
                    builder: (_, _) => const AccountsScreen(),
                  ),
                  GoRoute(
                    path: 'cards',
                    builder: (_, _) => const CardsScreen(),
                  ),
                  GoRoute(
                    path: 'savings',
                    builder: (_, _) => const SavingsScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        builder: (_, state) => SavingsPlanScreen(
                          planId: int.parse(state.pathParameters['id']!),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'scheduled',
                    builder: (_, _) => const ScheduledScreen(),
                  ),
                  GoRoute(
                    path: 'charts',
                    builder: (_, _) => const ChartsScreen(),
                  ),
                  GoRoute(
                    path: 'profile',
                    builder: (_, _) => const ProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
