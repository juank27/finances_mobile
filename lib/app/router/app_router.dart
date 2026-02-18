import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../presentation/auth/login_screen.dart';
import '../../presentation/auth/register_screen.dart';
import '../../presentation/onboarding/onboarding_screen.dart';
import '../../presentation/home/dashboard_screen.dart';
import '../../presentation/spaces/create_space_screen.dart';
import '../../presentation/spaces/space_settings_screen.dart';
import '../../presentation/expenses/add_expense_screen.dart';
import '../../presentation/expenses/expense_list_screen.dart';
import '../../presentation/expenses/expense_detail_screen.dart';
import '../../presentation/budgets/budget_screen.dart';
import '../../presentation/categories/categories_screen.dart';
import '../../presentation/shared/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/login' || 
                          state.matchedLocation == '/register' ||
                          state.matchedLocation == '/onboarding';

      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }
      if (isLoggedIn && isAuthRoute) {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
      GoRoute(path: '/create-space', builder: (context, state) => const CreateSpaceScreen()),
      GoRoute(path: '/space/:id', builder: (context, state) => SpaceSettingsScreen(spaceId: state.pathParameters['id']!)),
      GoRoute(path: '/space/:spaceId/expenses', builder: (context, state) => ExpenseListScreen(spaceId: state.pathParameters['spaceId']!)),
      GoRoute(path: '/space/:spaceId/add-expense', builder: (context, state) => AddExpenseScreen(spaceId: state.pathParameters['spaceId']!)),
      GoRoute(path: '/expense/:id', builder: (context, state) => ExpenseDetailScreen(expenseId: state.pathParameters['id']!)),
      GoRoute(path: '/space/:spaceId/budget', builder: (context, state) => BudgetScreen(spaceId: state.pathParameters['spaceId']!)),
      GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
    ],
  );
});

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
    GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/create-space', builder: (context, state) => const CreateSpaceScreen()),
    GoRoute(path: '/space/:id', builder: (context, state) => SpaceSettingsScreen(spaceId: state.pathParameters['id']!)),
    GoRoute(path: '/space/:spaceId/expenses', builder: (context, state) => ExpenseListScreen(spaceId: state.pathParameters['spaceId']!)),
    GoRoute(path: '/space/:spaceId/add-expense', builder: (context, state) => AddExpenseScreen(spaceId: state.pathParameters['spaceId']!)),
    GoRoute(path: '/expense/:id', builder: (context, state) => ExpenseDetailScreen(expenseId: state.pathParameters['id']!)),
    GoRoute(path: '/space/:spaceId/budget', builder: (context, state) => BudgetScreen(spaceId: state.pathParameters['spaceId']!)),
    GoRoute(path: '/categories', builder: (context, state) => const CategoriesScreen()),
  ],
);
