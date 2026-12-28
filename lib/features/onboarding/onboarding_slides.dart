import '../../core/assets.dart';

/// Four-slide Arabic copy paired with matching real site imagery from Public/.
abstract final class OnboardingCopy {
  static const String next = 'التالي';
  static const String skip = 'تخطي';
  static const String start = 'يلا نبدأ';
  static const String haveAccount = 'عندي حساب بالفعل';

  static const List<OnboardingSlide> slides = [
    OnboardingSlide(
      headline: 'وجبات جاهزة للطبخ',
      body: 'بوكس فيه كل المكونات مقاسة وجاهزة. تطبخ في ٢٠ لـ٣٠ دقيقة.',
      imageAsset: AppAssets.mockupBox,
      isSvg: true,
    ),
    OnboardingSlide(
      headline: 'على مزاجك',
      body: 'تخصص المكونات، تغير الكمية، أو تشيل اللي مش عايزه.',
      imageAsset: AppAssets.onboardingIngredients,
    ),
    OnboardingSlide(
      headline: 'محفظة سفرة',
      body: 'رصيد في محفظتك تدفع منه، وتقسط وجباتك على الشهر.',
      imageAsset: AppAssets.onboardingWalletPhoto,
    ),
    OnboardingSlide(
      headline: 'خطتك الأسبوعية',
      body: 'اختار وجباتك مرة واحدة، وتجيلك كل أسبوع من غير ما تطلب كل مرة.',
      imageAsset: AppAssets.onboardingMealPlate,
    ),
  ];
}

class OnboardingSlide {
  const OnboardingSlide({
    required this.headline,
    required this.body,
    required this.imageAsset,
    this.isSvg = false,
  });

  final String headline;
  final String body;
  final String imageAsset;
  final bool isSvg;
}
