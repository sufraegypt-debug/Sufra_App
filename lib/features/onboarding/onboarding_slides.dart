import '../../core/assets.dart';

/// Exact four-slide Arabic copy approved by the owner (D7a, D7b, D7c).
/// Do not edit without owner approval. Arabic only in this flow (task 7 §6).
abstract final class OnboardingCopy {
  static const String next = 'التالي';
  static const String skip = 'تخطي';
  static const String start = 'يلا نبدأ';

  static const List<OnboardingSlide> slides = [
    OnboardingSlide(
      headline: 'وجبات جاهزة للطبخ',
      body: 'بوكس فيه كل المكونات مقاسة وجاهزة. تطبخ في ٢٠ لـ٣٠ دقيقة.',
      illustrationAsset: AppAssets.onboardingCategory,
    ),
    OnboardingSlide(
      headline: 'على مزاجك',
      body: 'تخصص المكونات، تغير الكمية، أو تشيل اللي مش عايزه.',
      illustrationAsset: AppAssets.onboardingCustomise,
    ),
    OnboardingSlide(
      headline: 'محفظة سفرة',
      body: 'رصيد في محفظتك تدفع منه، وتقسط وجباتك على الشهر.',
      illustrationAsset: AppAssets.onboardingWallet,
    ),
    OnboardingSlide(
      headline: 'خطتك الأسبوعية',
      body: 'اختار وجباتك مرة واحدة، وتجيلك كل أسبوع من غير ما تطلب كل مرة.',
      illustrationAsset: AppAssets.onboardingWeekly,
    ),
  ];
}

class OnboardingSlide {
  const OnboardingSlide({
    required this.headline,
    required this.body,
    this.illustrationAsset,
  });

  final String headline;
  final String body;

  /// Flat red/yellow/cream vector drawn to task 7 §6 (D6).
  final String? illustrationAsset;
}
