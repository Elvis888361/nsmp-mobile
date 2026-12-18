import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/account.dart';
import 'screens/add_sensor.dart';
import 'screens/alerts.dart';
import 'screens/home.dart';
import 'screens/login.dart';
import 'screens/respond.dart';
import 'screens/sensor.dart';
import 'screens/topup.dart';
import 'screens/wallet.dart';
import 'session.dart';

class _Shell extends ConsumerWidget {
  final StatefulNavigationShell shell;
  const _Shell(this.shell);
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(alertsProvider).value?.unread ?? 0;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_outlined)),
            selectedIcon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications_rounded)),
            label: 'Alerts',
          ),
          const NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Wallet'),
          const NavigationDestination(icon: Icon(Icons.account_circle_outlined), selectedIcon: Icon(Icons.account_circle_rounded), label: 'Account'),
        ],
      ),
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final s = ref.read(sessionProvider);
      if (!s.ready) return null;
      final onLogin = state.matchedLocation == '/login';
      if (!s.signedIn && !onLogin) return '/login';
      if (s.signedIn && onLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => _Shell(shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/alerts', builder: (_, _) => const AlertsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/wallet', builder: (_, _) => const WalletScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/account', builder: (_, _) => const AccountScreen())]),
        ],
      ),
      GoRoute(path: '/sensor/:id', builder: (_, s) => SensorScreen(s.pathParameters['id']!)),
      GoRoute(path: '/respond/:id', builder: (_, s) => RespondScreen(s.pathParameters['id']!)),
      GoRoute(path: '/topup', builder: (_, s) => TopUpScreen(int.tryParse(s.uri.queryParameters['amount'] ?? '') ?? 0)),
      GoRoute(path: '/add-sensor', builder: (_, _) => const AddSensorScreen()),
    ],
  );
});
