import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/app_strings.dart';
import '../state/cart_count.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// App shell with 4-tab bottom navigation (§2.3).
/// No website logo bar or hamburger menu (§2.1, §4).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const List<_Destination> _destinations = [
    _Destination(Icons.home_outlined, '/', 'home'),
    _Destination(Icons.soup_kitchen_outlined, '/menu', 'menu'),
    _Destination(Icons.account_balance_wallet_outlined, '/wallet', 'wallet'),
    _Destination(Icons.person_outline, '/account', 'account'),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      body: child,
      bottomNavigationBar: _BottomBar(
        strings: strings,
        destinations: _destinations,
        currentLocation: location,
      ),
    );
  }
}

/// Reusable cart icon with red circular badge driven by [CartCountController].
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = CartCountController.maybeOf(context);
    final strings = AppStrings.of(context);

    Widget buildIcon(int value) => IconButton(
          tooltip: strings.comingSoon,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(strings.comingSoon)),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.shopping_cart_outlined,
                size: 24,
                color: AppColors.ink,
              ),
              if (value > 0)
                Positioned(
                  top: -6,
                  right: -8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    decoration: const BoxDecoration(
                      color: AppColors.sufraRed,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$value',
                      style: AppTypography.latin(
                        10,
                        weight: FontWeight.w700,
                        color: AppColors.surface,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );

    if (count == null) return buildIcon(0);
    return ValueListenableBuilder<int>(
      valueListenable: count,
      builder: (_, value, _) => buildIcon(value),
    );
  }
}

class _Destination {
  const _Destination(this.icon, this.path, this.key);

  final IconData icon;
  final String path;
  final String key;
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.strings,
    required this.destinations,
    required this.currentLocation,
  });

  final AppStrings strings;
  final List<_Destination> destinations;
  final String currentLocation;

  String _label(String key) => switch (key) {
        'home' => strings.navHome,
        'menu' => strings.navMenu,
        'wallet' => strings.navWallet,
        'account' => strings.navAccount,
        _ => strings.comingSoon,
      };

  bool _isSelected(_Destination d) {
    if (d.path == '/') {
      return currentLocation == '/' || currentLocation.startsWith('/product');
    }
    return currentLocation.startsWith(d.path);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final destination in destinations)
                Expanded(
                  child: _BottomBarItem(
                    icon: destination.icon,
                    label: _label(destination.key),
                    selected: _isSelected(destination),
                    onTap: () => context.go(destination.path),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.sufraRed : const Color(0xFF9E9E9E);
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.arabic(
              11,
              weight: selected ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
