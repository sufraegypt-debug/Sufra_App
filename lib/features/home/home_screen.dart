import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_scope.dart';
import '../../core/network/money_parser.dart';
import '../../core/state/cart_count.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/product.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/catalog_repository.dart';

/// Home screen from §4.4 and §5. Products come only from GET /products (§7.1).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late CatalogRepository _repository;
  Future<List<Product>>? _future;
  final _carouselScroll = ScrollController();
  final _menuKey = GlobalKey();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repository = CatalogRepository(ApiScope.of(context));
    _future ??= _repository.fetchHomeProducts();
  }

  @override
  void dispose() {
    _carouselScroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repository.fetchHomeProducts());
    await _future;
  }

  void _scrollToMenu() {
    final context = _menuKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.sufraRed,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SizedBox(height: AppSpacing.screenHorizontal),
          _HeroCard(strings: strings, onStartCooking: _scrollToMenu),
          const SizedBox(height: AppSpacing.sectionVerticalMin),
          KeyedSubtree(key: _menuKey, child: _MenuHeading(strings: strings)),
          const SizedBox(height: 16),
          _ProductCarousel(
            future: _future,
            strings: strings,
            onAdd: _addToCart,
            onRetry: _refresh,
          ),
        ],
      ),
    );
  }

  Future<void> _addToCart(Product product) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cartCount = CartCountController.maybeOf(context);
    try {
      final cart = await CartRepository(ApiScope.of(context))
          .addToCart(productId: product.id);
      if (!mounted) return;
      cartCount?.value = cart.itemCount;
      messenger.showSnackBar(
        SnackBar(
          content: Text('${strings.addedToCart}\n${strings.cartSavedNote}'),
        ),
      );
    } on ApiNetworkException {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(strings.networkError)));
    } on ApiException {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(strings.cartAddFailed)));
    }
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.strings, required this.onStartCooking});

  final AppStrings strings;
  final VoidCallback onStartCooking;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.sufraCream,
          borderRadius: AppRadii.outerPanelRadius,
        ),
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.sufraRed,
            borderRadius: AppRadii.cardRadius,
          ),
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.homeHeroTitle,
                textAlign: TextAlign.center,
                style: AppTypography.arabic(
                  24,
                  weight: FontWeight.w700,
                  color: AppColors.surface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                strings.homeHeroSubtitle,
                textAlign: TextAlign.center,
                style: AppTypography.arabic(14, color: AppColors.surface),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.sufraYellow,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: AppTypography.arabic(
                      16,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  onPressed: onStartCooking,
                  child: Text(strings.startCooking),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuHeading extends StatelessWidget {
  const _MenuHeading({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenHorizontal,
      ),
      child: Row(
        children: [
          Text(
            strings.menuTitle,
            style: AppTypography.arabic(
              24,
              weight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const Spacer(),
          Material(
            color: AppColors.sufraRed,
            borderRadius: AppRadii.chipRadius,
            child: InkWell(
              borderRadius: AppRadii.chipRadius,
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.comingSoon)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  strings.allMenu,
                  style: AppTypography.arabic(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.surface,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCarousel extends StatelessWidget {
  const _ProductCarousel({
    required this.future,
    required this.strings,
    required this.onAdd,
    required this.onRetry,
  });

  final Future<List<Product>>? future;
  final AppStrings strings;
  final ValueChanged<Product> onAdd;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(height: 340, child: StateViews.loading);
        }
        if (snapshot.hasError || snapshot.data == null) {
          return SizedBox(
            height: 200,
            child: StateViews.error(onRetry: onRetry),
          );
        }
        final products = snapshot.data!;
        if (products.isEmpty) return StateViews.empty;

        return SizedBox(
          height: 356,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const PageScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => SizedBox(
              width: 280,
              child: _ProductCard(
                product: products[index],
                index: index,
                strings: strings,
                onAdd: onAdd,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.index,
    required this.strings,
    required this.onAdd,
  });

  final Product product;
  final int index;
  final AppStrings strings;
  final ValueChanged<Product> onAdd;

  bool get _tileIsYellow => index.isEven;

  @override
  Widget build(BuildContext context) {
    final tileColor =
        _tileIsYellow ? AppColors.sufraYellow : AppColors.sufraRed;
    final badgeColor =
        _tileIsYellow ? AppColors.sufraRed : AppColors.sufraYellow;
    final badgeTextColor =
        _tileIsYellow ? AppColors.surface : AppColors.ink;
    final badge = product.discountBadge;

    return Material(
      color: AppColors.surface,
      borderRadius: AppRadii.cardRadius,
      child: InkWell(
        borderRadius: AppRadii.cardRadius,
        onTap: () => context.push('/product/${product.slug}'),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: AppRadii.cardRadius,
                child: Container(
                  height: 172,
                  color: tileColor,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (product.imageUrl != null &&
                          product.imageUrl!.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: product.imageUrl!,
                          fit: BoxFit.contain,
                          errorWidget: (_, _, _) => const SizedBox.shrink(),
                        ),
                      if (badge != null && badge.isNotEmpty)
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor,
                              borderRadius: AppRadii.chipRadius,
                            ),
                            child: Text(
                              badge,
                              style: AppTypography.latin(
                                12,
                                weight: FontWeight.w700,
                                color: badgeTextColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.displayName(true),
                style: AppTypography.arabic(
                  20,
                  weight: FontWeight.w700,
                  color: AppColors.inkSoft,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                product.displayShortDescription(true) ??
                    product.displayDescription(true),
                style: AppTypography.arabic(12, color: AppColors.muted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Flexible(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: MoneyParser.format(product.displayPrice),
                            style: AppTypography.latin(
                              20,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          TextSpan(
                            text: ' ${strings.currencyEgp}',
                            style: AppTypography.arabic(
                              13,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (product.hasDiscount) ...[
                    const SizedBox(width: 6),
                    Text(
                      MoneyParser.format(product.basePrice),
                      style: AppTypography.latin(
                        14,
                        color: AppColors.sufraRed,
                      ).copyWith(decoration: TextDecoration.lineThrough),
                    ),
                  ],
                  const Spacer(),
                  _AddButton(onTap: () => onAdd(product)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sufraRed,
      borderRadius: AppRadii.chipRadius,
      child: InkWell(
        borderRadius: AppRadii.chipRadius,
        onTap: onTap,
        child: const SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Icon(Icons.add, size: 22, color: AppColors.surface),
          ),
        ),
      ),
    );
  }
}
