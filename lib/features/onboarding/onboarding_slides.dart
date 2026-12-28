import '../../core/assets.dart';

/// Four-slide Arabic copy and site imagery for the revised onboarding (§1.5, §1.6).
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
    ),
    OnboardingSlide(
      headline: 'على مزاجك',
      body: 'تخصص المكونات، تغير الكمية، أو تشيل اللي مش عايزه.',
      imageAsset: AppAssets.iconMeal,
    ),
    OnboardingSlide(
      headline: 'محفظة سفرة',
      body: 'رصيد في محفظتك تدفع منه، وتقسط وجباتك على الشهر.',
      imageAsset: AppAssets.iconWallet,
    ),
    OnboardingSlide(
      headline: 'خطتك الأسبوعية',
      body: 'اختار وجباتك مرة واحدة، وتجيلك كل أسبوع من غير ما تطلب كل مرة.',
      imageAsset: AppAssets.sufraWeekly,
    ),
  ];
}

class OnboardingSlide {
  const OnboardingSlide({
    required this.headline,
    required this.body,
    required this.imageAsset,
  });

  final String headline;
  final String body;
  final String imageAsset;
}
