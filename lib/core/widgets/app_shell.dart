import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../assets.dart';
import '../localization/app_strings.dart';
import '../state/cart_count.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Top bar and bottom navigation from §4.4.
/// D4: Menu, Wallet and Account tabs are hidden until their phase;
/// add them to [_destinations] when those phases land.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const List<_Destination> _destinations = [
    _Destination(Icons.home_outlined, 'home'),
    // _Destination(Icons.soup_kitchen_outlined, 'menu'),
    // _Destination(Icons.account_balance_wallet_outlined, 'wallet'),
    // _Destination(Icons.person_outline, 'account'),
  ];

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final cartCount = CartCountController.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 84,
                child: SvgPicture.asset(AppAssets.brandLogoRed),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Search',
                onPressed: () => _showComingSoon(context),
                icon: const Icon(Icons.search_outlined,
                    size: 24, color: AppColors.ink),
              ),
              _CartIconButton(count: cartCount),
              IconButton(
                tooltip: strings.navAccount,
                onPressed: () => _showComingSoon(context),
                icon: const Icon(Icons.person_outline,
                    size: 24, color: AppColors.ink),
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: _BottomBar(
        strings: strings,
        destinations: _destinations,
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.of(context).comingSoon)),
    );
  }
}

class _CartIconButton extends StatelessWidget {
  const _CartIconButton({required this.count});

  final ValueNotifier<int> count;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: count,
      builder: (context, value, _) {
        return IconButton(
          tooltip: 'Cart',
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppStrings.of(context).comingSoon)),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_cart_outlined,
                  size: 24, color: AppColors.ink),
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
      },
    );
  }
}

class _Destination {
  const _Destination(this.icon, this.route);

  final IconData icon;
  final String route;
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.strings,
    required this.destinations,
  });

  final AppStrings strings;
  final List<_Destination> destinations;

  String _label(String route) => switch (route) {
        'home' => strings.navHome,
        'menu' => strings.navMenu,
        'wallet' => strings.navWallet,
        'account' => strings.navAccount,
        _ => strings.comingSoon,
      };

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
                    label: _label(destination.route),
                    selected: destination.route == 'home',
                    onTap: () {},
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
    final color = selected ? AppColors.sufraRed : AppColors.mutedLight;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.arabic(11.5, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
