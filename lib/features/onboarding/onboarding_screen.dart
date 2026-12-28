import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/assets.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_typography.dart';
import 'onboarding_slides.dart';
import 'onboarding_store.dart';

/// Rebuilt onboarding (§1.2–§1.6):
/// - Small red Sufra wordmark in top corner (64 wide).
/// - Top ~42% white area with 3 rotated #FFEB3B rounded rectangles behind the
///   photo cutout, interpolating smoothly from PageController offset.
/// - Placeholders for the 3 outstanding transparent brand PNGs (§1.2b).
/// - Locked Almarai typography (§1.4) on white below the shapes.
/// - Slides 1–3: التالي pill + تخطي beside it; Slide 4: stacked CTAs.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.store,
    required this.gate,
  });

  final OnboardingStore store;
  final OnboardingGate gate;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  double _pageOffset = 0;
  int _index = 0;

  bool get _isLast => _index == OnboardingCopy.slides.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      final page = _pageController.page;
      if (page != null && mounted) {
        setState(() => _pageOffset = page);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await widget.store.markSeen();
    widget.gate.seen = true;
    if (mounted) context.go('/');
  }

  void _advance() {
    if (_isLast) {
      _finish();
      return;
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final next = _index + 1;
    if (reduceMotion) {
      _pageController.jumpToPage(next);
    } else {
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _showLoginComingSoon() {
    final strings = AppStrings.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.outerPanel),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                OnboardingCopy.haveAccount,
                style: _almarai(20, FontWeight.w700, AppColors.inkSoft, 1.4),
              ),
              const SizedBox(height: 8),
              Text(
                strings.comingSoon,
                style: _almarai(16, FontWeight.w400, AppColors.muted, 1.6),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(strings.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final shapeOffset = reduceMotion ? _index.toDouble() : _pageOffset;
    final slide = OnboardingCopy.slides[_index];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final topHeight = (constraints.maxHeight * 0.42).clamp(180.0, 360.0);
            final cutoutWidth = (constraints.maxWidth * 0.60).clamp(160.0, 260.0);

            return Column(
              children: [
                // Top area: wordmark + 3 continuous yellow shapes + photo cutout
                SizedBox(
                  height: topHeight,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 12,
                        right: 16,
                        child: SizedBox(
                          width: 64,
                          child: SvgPicture.asset(AppAssets.brandLogoRed),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ConfettiShapesPainter(
                            pageOffset: shapeOffset,
                          ),
                        ),
                      ),
                      // Invisible PageView across the top & middle for swiping,
                      // with cross-fading cutout over the yellow shapes.
                      PageView.builder(
                        controller: _pageController,
                        itemCount: OnboardingCopy.slides.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) => Center(
                          child: _PhotoCutout(
                            slideIndex: i,
                            slide: OnboardingCopy.slides[i],
                            width: cutoutWidth,
                            height: topHeight * 0.84,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Text area on white — nothing sits on yellow (§1.2)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragEnd: (details) {
                      final v = details.primaryVelocity ?? 0;
                      if (v > 200) {
                        _advance();
                      } else if (v < -200 && _index > 0) {
                        _pageController.animateToPage(
                          _index - 1,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: Column(
                          key: ValueKey<int>(_index),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              slide.headline,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _almarai(
                                28,
                                FontWeight.w800,
                                AppColors.sufraRed,
                                1.35,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide.body,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _almarai(
                                16,
                                FontWeight.w400,
                                AppColors.inkSoft,
                                1.75,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _PageDots(index: _index),
                const SizedBox(height: 16),
                if (!_isLast)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: _advance,
                              style: FilledButton.styleFrom(
                                shape: AppRadii.pill,
                                backgroundColor: AppColors.sufraRed,
                                foregroundColor: AppColors.surface,
                                textStyle: _almarai(
                                  17,
                                  FontWeight.w700,
                                  AppColors.surface,
                                  1.2,
                                ),
                              ),
                              child: const Text(OnboardingCopy.next),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: _finish,
                          borderRadius: AppRadii.chipRadius,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Text(
                              OnboardingCopy.skip,
                              style: _almarai(
                                14,
                                FontWeight.w500,
                                AppColors.muted,
                                1.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _advance,
                        style: FilledButton.styleFrom(
                          shape: AppRadii.pill,
                          backgroundColor: AppColors.sufraRed,
                          foregroundColor: AppColors.surface,
                          textStyle: _almarai(
                            17,
                            FontWeight.w700,
                            AppColors.surface,
                            1.2,
                          ),
                        ),
                        child: const Text(OnboardingCopy.start),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: _showLoginComingSoon,
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.sufraRed,
                          side: const BorderSide(color: AppColors.sufraRed),
                          shape: AppRadii.pill,
                          textStyle: _almarai(
                            17,
                            FontWeight.w700,
                            AppColors.sufraRed,
                            1.2,
                          ),
                        ),
                        child: const Text(OnboardingCopy.haveAccount),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    );
  }
}

TextStyle _almarai(
  double size,
  FontWeight weight,
  Color color,
  double height,
) =>
    TextStyle(
      fontFamily: AppFonts.arabic,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: 0,
    );

/// Photo cutout slot over the yellow shapes (§1.2, §1.2b).
/// Slides 1, 2 and 4 await the 3 transparent PNGs from the owner's asset set;
/// Slide 3 uses SufraWallet.svg.
class _PhotoCutout extends StatelessWidget {
  const _PhotoCutout({
    required this.slideIndex,
    required this.slide,
    required this.width,
    required this.height,
  });

  final int slideIndex;
  final OnboardingSlide slide;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    // Slide 3 (index 2): SufraWallet.svg exists in assets.
    if (slideIndex == 2) {
      return SizedBox(
        width: width,
        height: height,
        child: SvgPicture.asset(
          slide.imageAsset,
          fit: BoxFit.contain,
        ),
      );
    }

    // Slides 1, 2, 4: clean transparent-slot placeholder until the 3 brand
    // PNGs (woman with bag, open kraft box, delivery rider) are supplied.
    final icon = switch (slideIndex) {
      0 => Icons.inventory_2_outlined,
      1 => Icons.tune_outlined,
      _ => Icons.delivery_dining_outlined,
    };

    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Icon(
          icon,
          size: math.min(width, height) * 0.45,
          color: AppColors.inkSoft.withValues(alpha: 0.75),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < OnboardingCopy.slides.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: i == index ? 20 : 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: i == index ? AppColors.sufraRed : const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
      ],
    );
  }
}

class _RectPose {
  const _RectPose(this.cx, this.cy, this.w, this.h, this.angleDeg);

  final double cx;
  final double cy;
  final double w;
  final double h;
  final double angleDeg;
}

/// Three overlapping rotated #FFEB3B rounded rectangles behind the cutout (§1.2, §1.3).
class _ConfettiShapesPainter extends CustomPainter {
  const _ConfettiShapesPainter({required this.pageOffset});

  final double pageOffset;

  static const _arrangements = <List<_RectPose>>[
    // Slide 1: high and tight
    [
      _RectPose(0.42, 0.42, 0.34, 0.36, -12),
      _RectPose(0.58, 0.46, 0.32, 0.34, 14),
      _RectPose(0.50, 0.58, 0.36, 0.28, -5),
    ],
    // Slide 2: spread and rotate the other way
    [
      _RectPose(0.36, 0.48, 0.36, 0.34, 15),
      _RectPose(0.62, 0.40, 0.34, 0.36, -16),
      _RectPose(0.48, 0.60, 0.38, 0.28, 8),
    ],
    // Slide 3: drop and overlap more
    [
      _RectPose(0.45, 0.54, 0.36, 0.36, -8),
      _RectPose(0.55, 0.58, 0.34, 0.34, 11),
      _RectPose(0.50, 0.64, 0.32, 0.30, -14),
    ],
    // Slide 4: settle almost flat
    [
      _RectPose(0.42, 0.50, 0.35, 0.32, -3),
      _RectPose(0.58, 0.52, 0.35, 0.32, 4),
      _RectPose(0.50, 0.58, 0.38, 0.26, -1),
    ],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = pageOffset.clamp(0.0, (_arrangements.length - 1).toDouble());
    final low = clamped.floor();
    final high = clamped.ceil();
    final t = clamped - low;

    final a0 = _arrangements[low];
    final a1 = _arrangements[high];

    final paint = Paint()
      ..color = AppColors.sufraYellow
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 3; i++) {
      final p0 = a0[i];
      final p1 = a1[i];
      final cx = lerpDouble(p0.cx, p1.cx, t)! * size.width;
      final cy = lerpDouble(p0.cy, p1.cy, t)! * size.height;
      final w = lerpDouble(p0.w, p1.w, t)! * size.width;
      final h = lerpDouble(p0.h, p1.h, t)! * size.height;
      final angle = lerpDouble(p0.angleDeg, p1.angleDeg, t)! * (math.pi / 180);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          const Radius.circular(20),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiShapesPainter oldDelegate) =>
      oldDelegate.pageOffset != pageOffset;
}
