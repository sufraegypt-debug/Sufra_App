import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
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
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/pricing.dart';
import '../../data/models/product.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/pricing_repository.dart';

/// Product detail screen matching §4.4, §7.2, §7.3 and docs/ref-product.png.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late CatalogRepository _catalogRepo;
  late PricingRepository _pricingRepo;
  late CartRepository _cartRepo;

  Product? _product;
  Object? _error;
  bool _loading = true;
  bool _adding = false;

  int _galleryIndex = 0;
  final Map<String, double> _quantities = {};
  final Map<String, String> _selectedOptions = {};
  final Map<String, IngredientPricingLine> _pricingLines = {};
  double? _calculatedDisplayEgp;

  Timer? _pricingDebounce;
  CancelToken? _pricingCancelToken;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final api = ApiScope.of(context);
    _catalogRepo = CatalogRepository(api);
    _pricingRepo = PricingRepository(api);
    _cartRepo = CartRepository(api);
    if (_loading && _product == null && _error == null) {
      _loadProduct();
    }
  }

  @override
  void dispose() {
    _pricingDebounce?.cancel();
    _pricingCancelToken?.cancel();
    super.dispose();
  }

  Future<void> _loadProduct() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final product = await _catalogRepo.fetchProduct(widget.slug);
      if (!mounted) return;
      _initSelections(product);
      setState(() {
        _product = product;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _initSelections(Product product) {
    _quantities.clear();
    _selectedOptions.clear();
    _pricingLines.clear();
    _calculatedDisplayEgp = null;
    for (final ing in product.ingredients) {
      final initial = ing.defaultQuantity > 0 ? ing.defaultQuantity : ing.quantity;
      _quantities[ing.id] = initial.clamp(ing.minQuantity, ing.maxQuantity);
    }
    for (final group in product.customizationGroups) {
      if (group.isRequired && group.options.isNotEmpty) {
        _selectedOptions[group.id] = group.options.first.id;
      }
    }
  }

  void _schedulePricingRecalculation() {
    _pricingDebounce?.cancel();
    _pricingDebounce = Timer(const Duration(milliseconds: 350), _recalculatePrice);
  }

  Future<void> _recalculatePrice() async {
    final product = _product;
    if (product == null) return;

    _pricingCancelToken?.cancel();
    final token = CancelToken();
    _pricingCancelToken = token;

    try {
      final result = await _pricingRepo.calculate(
        productId: product.id,
        quantities: Map<String, double>.from(_quantities),
        selectedOptions: _selectedOptions.entries
            .map((e) => {'groupId': e.key, 'optionId': e.value})
            .toList(growable: false),
        clientSuppliedPriceEgp: _calculatedDisplayEgp ?? product.displayPrice,
        cancelToken: token,
      );
      if (!mounted || token.isCancelled) return;
      setState(() {
        _calculatedDisplayEgp = result.displayEgp;
        _pricingLines.clear();
        for (final line in result.ingredientLines) {
          _pricingLines[line.ingredientId] = line;
          _quantities[line.ingredientId] = line.clampedQuantity;
        }
      });
    } catch (_) {
      // Keep last known price if cancelled or transient error.
    }
  }

  Future<void> _addToCart() async {
    final product = _product;
    if (product == null || _adding) return;

    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cartCount = CartCountController.maybeOf(context);

    setState(() => _adding = true);
    try {
      final customizationData = <Map<String, dynamic>>[
        for (final entry in _quantities.entries)
          {'ingredientId': entry.key, 'quantity': entry.value},
        for (final entry in _selectedOptions.entries)
          {'groupId': entry.key, 'optionId': entry.value},
      ];
      final cart = await _cartRepo.addToCart(
        productId: product.id,
        quantity: 1,
        customizationData: customizationData,
      );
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
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  void _onBuyNow() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.of(context).comingSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    if (_loading) {
      return Center(
        child: Text(
          strings.loadingProduct,
          style: AppTypography.arabic(14, color: AppColors.mutedLight),
        ),
      );
    }

    if (_error != null) {
      final err = _error;
      final isNotFound = err is ApiServerException &&
          (err.statusCode == 404 || err.code == 'NOT_FOUND');
      if (isNotFound) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings.productNotFound,
                  style: AppTypography.arabic(
                    16,
                    weight: FontWeight.w700,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                  child: Text(strings.backToMenu),
                ),
              ],
            ),
          ),
        );
      }
      return StateViews.error(onRetry: _loadProduct);
    }

    final product = _product!;
    final isArabic = strings.isArabic;
    final images = product.galleryImages();
    final steps = product.recipe?.stepsFor(isArabic) ?? const <String>[];
    final displayPrice = _calculatedDisplayEgp ?? product.displayPrice;

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadProduct,
            color: AppColors.sufraRed,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Stack(
                  children: [
                    _ProductGallery(
                      images: images,
                      currentIndex: _galleryIndex,
                      onPageChanged: (i) => setState(() => _galleryIndex = i),
                    ),
                    SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              },
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                size: 20,
                                color: AppColors.ink,
                              ),
                            ),
                            const Spacer(),
                            const CartIconButton(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    20,
                    AppSpacing.screenHorizontal,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        product.displayName(isArabic),
                        style: AppTypography.arabic(
                          30,
                          weight: FontWeight.w700,
                          color: AppColors.sufraRed,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.displayDescription(isArabic),
                        style: AppTypography.arabic(
                          16,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _PriceRow(
                        displayPrice: displayPrice,
                        basePrice: product.basePrice,
                        hasDiscount: product.hasDiscount,
                        currency: strings.currencyCompact,
                      ),
                      if (product.servingsDefault > 0 ||
                          product.prepTime > 0) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (product.servingsDefault > 0)
                              _MetaChip(
                                label:
                                    '${strings.serves} ${product.servingsDefault}',
                              ),
                            if (product.prepTime > 0)
                              _MetaChip(
                                label:
                                    '${strings.prepTime} ${product.prepTime} ${strings.minutes}',
                              ),
                          ],
                        ),
                      ],
                      if (product.ingredients.isNotEmpty ||
                          product.customizationGroups.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(
                          strings.customize,
                          style: AppTypography.arabic(
                            20,
                            weight: FontWeight.w700,
                            color: AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final ing in product.ingredients)
                          _IngredientRow(
                            ingredient: ing,
                            quantity: _quantities[ing.id] ?? ing.defaultQuantity,
                            pricingLine: _pricingLines[ing.id],
                            isArabic: isArabic,
                            strings: strings,
                            onChanged: (val) {
                              setState(() => _quantities[ing.id] = val);
                              _schedulePricingRecalculation();
                            },
                          ),
                        for (final group in product.customizationGroups)
                          _CustomizationGroupSection(
                            group: group,
                            selectedOptionId: _selectedOptions[group.id],
                            onSelected: (optionId) {
                              setState(() => _selectedOptions[group.id] = optionId);
                              _schedulePricingRecalculation();
                            },
                          ),
                      ],
                      if (steps.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text(
                          strings.cookingSteps,
                          style: AppTypography.arabic(
                            20,
                            weight: FontWeight.w700,
                            color: AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < steps.length; i++)
                          _StepRow(number: i + 1, text: steps[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _BottomActionBar(
          strings: strings,
          adding: _adding,
          outOfStock: product.isOutOfStock,
          onAddToCart: _addToCart,
          onBuyNow: _onBuyNow,
        ),
      ],
    );
  }
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({
    required this.images,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 284,
      decoration: const BoxDecoration(
        color: AppColors.sufraYellow,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadii.outerPanel),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: images.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.fastfood_outlined,
                      size: 72,
                      color: AppColors.ink,
                    ),
                  )
                : PageView.builder(
                    itemCount: images.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (_, index) => Padding(
                      padding: const EdgeInsets.fromLTRB(32, 20, 32, 8),
                      child: CachedNetworkImage(
                        imageUrl: images[index],
                        fit: BoxFit.contain,
                        errorWidget: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
          ),
          if (images.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == currentIndex
                            ? AppColors.ink
                            : AppColors.ink.withValues(alpha: 0.25),
                      ),
                    ),
                ],
              ),
            )
          else
            const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.displayPrice,
    required this.basePrice,
    required this.hasDiscount,
    required this.currency,
  });

  final double displayPrice;
  final double basePrice;
  final bool hasDiscount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          MoneyParser.format(displayPrice),
          style: AppTypography.latin(
            30,
            weight: FontWeight.w800,
            color: AppColors.ink,
            heading: true,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          currency,
          style: AppTypography.arabic(
            20,
            weight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 12),
          Text(
            MoneyParser.format(basePrice),
            style: AppTypography.latin(
              18,
              color: AppColors.sufraRed,
            ).copyWith(decoration: TextDecoration.lineThrough),
          ),
        ],
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.sufraCream,
        borderRadius: AppRadii.chipRadius,
      ),
      child: Text(
        label,
        style: AppTypography.arabic(
          12,
          weight: FontWeight.w700,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.ingredient,
    required this.quantity,
    required this.pricingLine,
    required this.isArabic,
    required this.strings,
    required this.onChanged,
  });

  final Ingredient ingredient;
  final double quantity;
  final IngredientPricingLine? pricingLine;
  final bool isArabic;
  final AppStrings strings;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final disabled = pricingLine?.disabled ?? !ingredient.isActive;
    final min = ingredient.minQuantity;
    final max = pricingLine?.effectiveMaxQuantity ?? ingredient.maxQuantity;
    final canSlide = !disabled && max > min;
    final step = ingredient.step > 0 ? ingredient.step : 1.0;
    final divisions = canSlide ? ((max - min) / step).round() : null;
    final unit = ingredient.unitLabelAr?.isNotEmpty == true
        ? ingredient.unitLabelAr!
        : ingredient.unit;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardRadius,
        border: Border.all(color: AppColors.line),
      ),
      child: Opacity(
        opacity: disabled ? 0.5 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (ingredient.imageUrl != null &&
                    ingredient.imageUrl!.isNotEmpty) ...[
                  ClipRRect(
                    borderRadius: AppRadii.chipRadius,
                    child: CachedNetworkImage(
                      imageUrl: ingredient.imageUrl!,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox(width: 40, height: 40),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ingredient.displayName(isArabic),
                        style: AppTypography.arabic(
                          14,
                          weight: FontWeight.w700,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      Text(
                        ingredient.isRequired
                            ? strings.essential
                            : strings.optional,
                        style: AppTypography.arabic(
                          11,
                          color: AppColors.mutedLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${MoneyParser.format(quantity)} $unit',
                  style: AppTypography.arabic(
                    13,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            if (canSlide)
              Slider(
                value: quantity.clamp(min, max),
                min: min,
                max: max,
                divisions: divisions != null && divisions > 0 ? divisions : null,
                activeColor: AppColors.sufraRed,
                inactiveColor: AppColors.line,
                onChanged: onChanged,
              ),
            if (disabled &&
                pricingLine?.disabledReasonAr != null &&
                pricingLine!.disabledReasonAr!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  pricingLine!.disabledReasonAr!,
                  style: AppTypography.arabic(11, color: AppColors.sufraRed),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomizationGroupSection extends StatelessWidget {
  const _CustomizationGroupSection({
    required this.group,
    required this.selectedOptionId,
    required this.onSelected,
  });

  final CustomizationGroup group;
  final String? selectedOptionId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.name,
            style: AppTypography.arabic(
              14,
              weight: FontWeight.w700,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in group.options)
                ChoiceChip(
                  label: Text(option.name),
                  selected: option.id == selectedOptionId,
                  selectedColor: AppColors.sufraYellow,
                  onSelected: (_) => onSelected(option.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.sufraRed,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: AppTypography.latin(
                13,
                weight: FontWeight.w700,
                color: AppColors.surface,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTypography.arabic(14, color: AppColors.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.strings,
    required this.adding,
    required this.outOfStock,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  final AppStrings strings;
  final bool adding;
  final bool outOfStock;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        12,
        AppSpacing.screenHorizontal,
        12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: (adding || outOfStock) ? null : onAddToCart,
              child: Text('+  ${strings.addToCart}'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: outOfStock ? null : onBuyNow,
              child: Text(strings.buyNow),
            ),
          ),
        ],
      ),
    );
  }
}
