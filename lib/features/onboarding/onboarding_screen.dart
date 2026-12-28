import 'dart:ui' show lerpDouble;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_typography.dart';
import 'onboarding_slides.dart';
import 'onboarding_store.dart';

/// Rebuilt onboarding (§1): one continuous wavy yellow band driven by
/// PageController offset, real site imagery, locked Almarai typography,
/// and two stacked CTAs on the final slide.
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.outerPanel)),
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
    final bandOffset = reduceMotion ? _index.toDouble() : _pageOffset;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _WavyBandPainter(pageOffset: bandOffset),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: OnboardingCopy.slides.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) => _SlidePage(
                      slide: OnboardingCopy.slides[i],
                      reduceMotion: reduceMotion,
                    ),
                  ),
                ),
                _PageDots(index: _index),
                const SizedBox(height: 16),
                if (!_isLast) ...[
                  InkWell(
                    onTap: _finish,
                    borderRadius: AppRadii.chipRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        OnboardingCopy.skip,
                        style: _almarai(14, FontWeight.w500, AppColors.muted, 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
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
                      child: Text(
                        _isLast ? OnboardingCopy.start : OnboardingCopy.next,
                      ),
                    ),
                  ),
                ),
                if (_isLast) ...[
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
            ),
          ),
        ],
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

class _SlidePage extends StatelessWidget {
  const _SlidePage({
    required this.slide,
    required this.reduceMotion,
  });

  final OnboardingSlide slide;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final imageSize = (constraints.maxHeight * 0.45).clamp(160.0, 250.0);
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(height: constraints.maxHeight * 0.10),
              Flexible(
                child: SizedBox(
                  width: imageSize,
                  height: imageSize,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: SvgPicture.asset(
                      slide.imageAsset,
                      key: ValueKey<String>(slide.imageAsset),
                      width: imageSize,
                      height: imageSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                slide.headline,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _almarai(28, FontWeight.w800, AppColors.sufraRed, 1.35),
              ),
              const SizedBox(height: 10),
              Text(
                slide.body,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _almarai(16, FontWeight.w400, AppColors.inkSoft, 1.75),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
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

/// Single continuous wavy yellow band (§1.2, §1.3).
/// Straight on the right edge (0 radius), flowing cubic bezier on the left edge
/// at ~78% width, interpolating smoothly across four wave profiles.
class _WavyBandPainter extends CustomPainter {
  const _WavyBandPainter({required this.pageOffset});

  final double pageOffset;

  static const _profiles = [
    // Slide 1: gentle and centred
    (bulgeY: 0.46, amplitude: 0.09, spread: 0.24),
    // Slide 2: bulge moves up and widens
    (bulgeY: 0.34, amplitude: 0.12, spread: 0.30),
    // Slide 3: bulge moves down
    (bulgeY: 0.60, amplitude: 0.10, spread: 0.26),
    // Slide 4: almost flat
    (bulgeY: 0.50, amplitude: 0.025, spread: 0.25),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final clamped = pageOffset.clamp(0.0, (_profiles.length - 1).toDouble());
    final low = clamped.floor();
    final high = clamped.ceil();
    final t = clamped - low;

    final p0 = _profiles[low];
    final p1 = _profiles[high];

    final bulgeY = lerpDouble(p0.bulgeY, p1.bulgeY, t)!;
    final amplitude = lerpDouble(p0.amplitude, p1.amplitude, t)!;
    final spread = lerpDouble(p0.spread, p1.spread, t)!;

    // Subtle vertical drift (<= 24px) for depth across pages.
    final drift = (clamped / (_profiles.length - 1)) * 20.0;
    final baseLeft = size.width * 0.22;
    final bulgeOffset = size.width * amplitude;

    final topCtrlY = (size.height * (bulgeY - spread)) + drift;
    final midY = (size.height * bulgeY) + drift;
    final botCtrlY = (size.height * (bulgeY + spread)) + drift;

    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(baseLeft, 0)
      ..cubicTo(
        baseLeft - bulgeOffset * 0.6,
        topCtrlY * 0.65,
        baseLeft + bulgeOffset,
        topCtrlY,
        baseLeft + bulgeOffset * 0.45,
        midY,
      )
      ..cubicTo(
        baseLeft - bulgeOffset * 0.35,
        botCtrlY,
        baseLeft + bulgeOffset * 0.5,
        (botCtrlY + size.height) * 0.5,
        baseLeft,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..close();

    final paint = Paint()
      ..color = AppColors.sufraYellow
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavyBandPainter oldDelegate) =>
      oldDelegate.pageOffset != pageOffset;
}
