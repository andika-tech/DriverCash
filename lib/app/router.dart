import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_routes.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/expenses/presentation/expense_form_screen.dart';
import '../features/orders/presentation/order_form_screen.dart';
import '../features/orders/presentation/orders_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/wallet/presentation/wallet_screen.dart';
import 'main_shell.dart';

GoRouter buildRouter() {
  // Navigator paling luar: dipakai agar form tampil penuh (tanpa bilah tab).
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: AppRoutes.beranda,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.beranda,
              builder: (context, state) => const DashboardScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.orderan,
              builder: (context, state) => const OrdersScreen(),
              routes: [
                GoRoute(
                  path: 'baru',
                  parentNavigatorKey: rootKey,
                  builder: (context, state) => const OrderFormScreen(),
                ),
                GoRoute(
                  path: 'ubah/:id',
                  parentNavigatorKey: rootKey,
                  builder: (context, state) =>
                      OrderFormScreen(orderId: state.pathParameters['id']),
                ),
                GoRoute(
                  path: 'pengeluaran/baru',
                  parentNavigatorKey: rootKey,
                  builder: (context, state) => const ExpenseFormScreen(),
                ),
                GoRoute(
                  path: 'pengeluaran/ubah/:id',
                  parentNavigatorKey: rootKey,
                  builder: (context, state) => ExpenseFormScreen(
                      expenseId: state.pathParameters['id']),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.laporan,
              builder: (context, state) => const ReportsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.dompet,
              builder: (context, state) => const WalletScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.pengaturan,
              builder: (context, state) => const SettingsScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
}

/// Riverpod menyediakan satu router untuk seluruh aplikasi.
final routerProvider = Provider<GoRouter>((ref) => buildRouter());