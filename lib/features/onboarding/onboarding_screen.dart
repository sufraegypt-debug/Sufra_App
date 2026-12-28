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

/// Onboarding with a single continuous edge-to-edge curved yellow strip
/// in the upper third, real imagery from Public/ centred on the strip,
/// locked Almarai typography, and two stacked CTAs on slide 4.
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
    final stripOffset = reduceMotion ? _index.toDouble() : _pageOffset;
    final slide = OnboardingCopy.slides[_index];

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final visualHeight =
                (constraints.maxHeight * 0.50).clamp(230.0, 430.0);
            final imageWidth =
                (constraints.maxWidth * 0.82).clamp(240.0, 340.0);
            final imageHeight = (visualHeight * 0.90).clamp(200.0, 360.0);

            return Column(
              children: [
                // Upper area: full-width curved yellow strip behind a large hero image
                SizedBox(
                  height: visualHeight,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CurvedStripPainter(pageOffset: stripOffset),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 16,
                        child: SizedBox(
                          width: 64,
                          child: SvgPicture.asset(AppAssets.brandLogoRed),
                        ),
                      ),
                      PageView.builder(
                        controller: _pageController,
                        itemCount: OnboardingCopy.slides.length,
                        onPageChanged: (i) => setState(() => _index = i),
                        itemBuilder: (context, i) => Center(
                          child: _SlideImage(
                            slide: OnboardingCopy.slides[i],
                            width: imageWidth,
                            height: imageHeight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Text area on white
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

class _SlideImage extends StatelessWidget {
  const _SlideImage({
    required this.slide,
    required this.width,
    required this.height,
  });

  final OnboardingSlide slide;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: slide.isSvg
          ? SvgPicture.asset(slide.imageAsset, fit: BoxFit.contain)
          : Image.asset(slide.imageAsset, fit: BoxFit.contain),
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

class _StripPose {
  const _StripPose(
    this.topLeftY,
    this.topWave,
    this.topRightY,
    this.botLeftY,
    this.botWave,
    this.botRightY,
  );

  final double topLeftY;
  final double topWave;
  final double topRightY;
  final double botLeftY;
  final double botWave;
  final double botRightY;
}

/// One wide yellow strip spanning the full screen width edge-to-edge,
/// with soft curved top and bottom edges, interpolating across 4 poses.
class _CurvedStripPainter extends CustomPainter {
  const _CurvedStripPainter({required this.pageOffset});

  final double pageOffset;

  static const _poses = <_StripPose>[
    // Slide 1: gentle wave, ~60% of visual area (~30% of screen) behind big image
    _StripPose(0.24, -0.06, 0.20, 0.78, 0.07, 0.82),
    // Slide 2: wave shifts up on the left, dips on the right
    _StripPose(0.18, 0.07, 0.26, 0.82, -0.06, 0.76),
    // Slide 3: drops slightly and softens
    _StripPose(0.26, -0.05, 0.22, 0.84, 0.05, 0.80),
    // Slide 4: settles almost flat
    _StripPose(0.22, -0.02, 0.22, 0.78, 0.02, 0.78),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = pageOffset.clamp(0.0, (_poses.length - 1).toDouble());
    final low = clamped.floor();
    final high = clamped.ceil();
    final t = clamped - low;

    final p0 = _poses[low];
    final p1 = _poses[high];

    final topLeftY = lerpDouble(p0.topLeftY, p1.topLeftY, t)! * size.height;
    final topWave = lerpDouble(p0.topWave, p1.topWave, t)! * size.height;
    final topRightY = lerpDouble(p0.topRightY, p1.topRightY, t)! * size.height;
    final botLeftY = lerpDouble(p0.botLeftY, p1.botLeftY, t)! * size.height;
    final botWave = lerpDouble(p0.botWave, p1.botWave, t)! * size.height;
    final botRightY = lerpDouble(p0.botRightY, p1.botRightY, t)! * size.height;

    final path = Path()
      ..moveTo(0, topLeftY)
      ..cubicTo(
        size.width * 0.33,
        topLeftY + topWave,
        size.width * 0.66,
        topRightY - topWave,
        size.width,
        topRightY,
      )
      ..lineTo(size.width, botRightY)
      ..cubicTo(
        size.width * 0.66,
        botRightY + botWave,
        size.width * 0.33,
        botLeftY - botWave,
        0,
        botLeftY,
      )
      ..close();

    final paint = Paint()
      ..color = AppColors.sufraYellow
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedStripPainter oldDelegate) =>
      oldDelegate.pageOffset != pageOffset;
}
