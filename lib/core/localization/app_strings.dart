import 'package:material_ui/material_ui.dart';

/// Verbatim Arabic copy from §5, with English equivalents for D8.
/// Arabic is the default; English is selected by [AppLocaleController].
class AppStrings {
  AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  static AppStrings of(BuildContext context) =>
      AppStrings(AppLocaleController.of(context).value);

  // Home (§5 & Design revision §2.1)
  String get greetingHello => isArabic ? 'هالو' : 'Hello';
  String get greetingGuest => isArabic ? 'بيك' : 'there';
  String get homeSearchHint =>
      isArabic ? 'بتدور على إيه؟' : 'What are you looking for?';
  String get homeHeroTitle => isArabic
      ? 'بوكس الوجبات اللي يناسب ميزانيتك'
      : 'Meal kits that fit your budget';
  String get homeHeroSubtitle => isArabic
      ? 'وجبات سريعة التحضير، سهلة، ولذيذة من 125 جنيه للفرد'
      : 'Quick, easy, delicious meals from 125 EGP per person';
  String get startCooking => isArabic ? 'ابدأ الطبخ' : 'Start cooking';
  String get menuTitle => isArabic ? 'المنيو' : 'Menu';
  String get allMenu => isArabic ? 'كل المنيو' : 'All menu';
  String get currencyEgp => isArabic ? 'جنيه' : 'EGP';
  String get currencyCompact => isArabic ? 'ج.م' : 'EGP';

  // Product (§5)
  String get addToCart => isArabic ? 'ضيف للسلة' : 'Add to cart';
  String get buyNow => isArabic ? 'اشتري دلوقتي' : 'Buy now';
  String get serves => isArabic ? 'بيكفي' : 'Serves';
  String get prepTime => isArabic ? 'وقت التحضير' : 'Prep time';
  String get minutes => isArabic ? 'دقيقة' : 'min';
  String get ingredients => isArabic ? 'المكونات' : 'Ingredients';
  String get essential => isArabic ? 'أساسي' : 'Essential';
  String get optional => isArabic ? 'اختياري' : 'Optional';
  String get customize => isArabic ? 'عدّلها على مزاجك' : 'Make it yours';
  String get cookingSteps => isArabic ? 'خطوات الطبخ' : 'Cooking steps';
  String get quantity => isArabic ? 'الكمية' : 'Quantity';
  String get perPerson => isArabic ? 'للفرد' : 'per person';
  String get backToMenu => isArabic ? 'رجوع للمنيو' : 'Back to menu';
  String get productNotFound => isArabic ? 'المنتج مش موجود.' : 'Product not found.';
  String get loadingProduct => isArabic ? 'بنحمّل المنتج...' : 'Loading product...';
  String get addedToCart => isArabic ? 'اتضاف للسلة!' : 'Added to cart!';
  String get cartAddFailed =>
      isArabic ? 'مقدرناش نضيف المنتج للسلة.' : 'Could not add the product to the cart.';
  String get networkError =>
      isArabic ? 'خطأ في الشبكة. حاول تاني.' : 'Network error. Try again.';
  String get cartSavedNote => isArabic
      ? 'سلّتك اتحفظت. سجّل دخولك عشان تحفظها.'
      : 'Your cart is saved. Sign in to keep it.';

  // Common (§5)
  String get loading => isArabic ? 'جاري التحميل...' : 'Loading...';
  String get genericError => isArabic ? 'حصل خطأ.' : 'Something went wrong.';
  String get retry => isArabic ? 'حاول تاني' : 'Try again';
  String get back => isArabic ? 'رجوع' : 'Back';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get confirm => isArabic ? 'تأكيد' : 'Confirm';
  String get close => isArabic ? 'إغلاق' : 'Close';
  String get comingSoon => isArabic ? 'قريبًا' : 'Coming soon';

  // Nav (§5)
  String get navHome => isArabic ? 'الرئيسية' : 'Home';
  String get navMenu => isArabic ? 'المنيو' : 'Menu';
  String get navWallet => isArabic ? 'المحفظة' : 'Wallet';
  String get navAccount => isArabic ? 'حسابي' : 'Account';
}

/// Locale state for D8 (Arabic default, RTL; English optional).
class AppLocaleController extends InheritedNotifier<ValueNotifier<Locale>> {
  const AppLocaleController({
    super.key,
    required ValueNotifier<Locale> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<Locale> of(BuildContext context) {
    final controller = context
        .dependOnInheritedWidgetOfExactType<AppLocaleController>();
    return controller!.notifier!;
  }

  static TextDirection directionOf(BuildContext context) =>
      of(context).value.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr;
}
