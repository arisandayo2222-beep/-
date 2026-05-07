import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static const _destinations = [
    _NavDest(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'ホーム', path: '/dashboard'),
    _NavDest(icon: Icons.receipt_long_outlined, selectedIcon: Icons.receipt_long, label: '支出', path: '/expenses'),
    _NavDest(icon: Icons.bar_chart_outlined, selectedIcon: Icons.bar_chart, label: '分析', path: '/analytics'),
    _NavDest(icon: Icons.account_balance_wallet_outlined, selectedIcon: Icons.account_balance_wallet, label: '予算', path: '/budget'),
    _NavDest(icon: Icons.settings_outlined, selectedIcon: Icons.settings, label: '設定', path: '/settings'),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final idx = _destinations.indexWhere((d) => location.startsWith(d.path));
    return idx < 0 ? 0 : idx;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _selectedIndex(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return _WideLayout(
            selectedIndex: selectedIndex,
            destinations: _destinations,
            child: child,
          );
        }
        return _NarrowLayout(
          selectedIndex: selectedIndex,
          destinations: _destinations,
          child: child,
        );
      },
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final int selectedIndex;
  final List<_NavDest> destinations;
  final Widget child;

  const _NarrowLayout({
    required this.selectedIndex,
    required this.destinations,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (i) => context.go(destinations[i].path),
        destinations: destinations
            .map((d) => NavigationDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: d.label,
                ))
            .toList(),
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  final int selectedIndex;
  final List<_NavDest> destinations;
  final Widget child;

  const _WideLayout({
    required this.selectedIndex,
    required this.destinations,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) => context.go(destinations[i].path),
            labelType: NavigationRailLabelType.all,
            destinations: destinations
                .map((d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ))
                .toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavDest {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String path;

  const _NavDest({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.path,
  });
}
