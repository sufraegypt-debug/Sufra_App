import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radii.dart';
import '../../core/theme/app_typography.dart';
import 'onboarding_slides.dart';
import 'onboarding_store.dart';

/// Full-screen onboarding from task 7. No top bar, bottom nav, network call,
/// login ask, promo or permission prompt. Four approved Arabic slides (D7a–d).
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
  int _index = 0;
  final Set<int> _enteredSlides = {0};
  double _dragDelta = 0;

  bool get _isLast => _index == OnboardingCopy.slides.length - 1;

  void _goTo(int index) {
    final clamped = index.clamp(0, OnboardingCopy.slides.length - 1);
    if (clamped == _index) return;
    setState(() {
      _enteredSlides.add(clamped);
      _index = clamped;
    });
  }

  Future<void> _finish() async {
    await widget.store.markSeen();
    widget.gate.seen = true;
    if (mounted) context.go('/');
  }

  void _advance() {
    if (_isLast) {
      _finish();
    } else {
      _goTo(_index + 1);
    }
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    // RTL reading direction: dragging left advances to the next slide.
    if (_dragDelta < -48 || velocity < -200) {
      _advance();
    } else if (_dragDelta > 48 || velocity > 200) {
      _goTo(_index - 1);
    }
    _dragDelta = 0;
  }

  @override
  Widget build(BuildContext context) {
    final slide = OnboardingCopy.slides[_index];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => _dragDelta += details.delta.dx,
        onHorizontalDragEnd: _onHorizontalDragEnd,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeOutCubic,
                  transitionBuilder: (child, animation) => reduceMotion
                      ? FadeTransition(opacity: animation, child: child)
                      : _SlideAndFadeTransition(
                          animation: animation,
                          child: child,
                        ),
                  child: _SlideBody(
                    key: ValueKey<String>(slide.headline),
                    slide: slide,
                    animateEntrance:
                        reduceMotion ? false : _enteredSlides.contains(_index),
                  ),
                ),
              ),
              _PageDots(index: _index),
              const SizedBox(height: 20),
              if (!_isLast)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: _finish,
                    borderRadius: AppRadii.chipRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Text(
                        OnboardingCopy.skip,
                        style: AppTypography.arabic(
                          14,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: _advance,
                    style: FilledButton.styleFrom(
                      shape: AppRadii.pill,
                      backgroundColor: AppColors.sufraRed,
                      foregroundColor: AppColors.surface,
                    ),
                    child: Text(_isLast ? OnboardingCopy.start : OnboardingCopy.next),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideAndFadeTransition extends StatelessWidget {
  const _SlideAndFadeTransition({
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // In RTL the next slide enters from the left.
    final offset = Tween<Offset>(
      begin: const Offset(-0.08, 0),
      end: Offset.zero,
    ).animate(animation);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(position: offset, child: child),
    );
  }
}

class _SlideBody extends StatelessWidget {
  const _SlideBody({
    super.key,
    required this.slide,
    required this.animateEntrance,
  });

  final OnboardingSlide slide;
  final bool animateEntrance;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _IllustrationSlot(
            asset: slide.illustrationAsset,
            animateEntrance: animateEntrance,
          ),
          const SizedBox(height: 24),
          Text(
            slide.headline,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTypography.arabic(
              28,
              weight: FontWeight.w700,
              color: AppColors.sufraRed,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTypography.arabic(
              16,
              color: AppColors.inkSoft,
            ).copyWith(height: 1.6),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

/// Reserved 260×260 art slot. Owner supplies four flat red/yellow vector SVGs;
/// no substitute illustration is drawn (task 7 §8).
class _IllustrationSlot extends StatelessWidget {
  const _IllustrationSlot({
    required this.asset,
    required this.animateEntrance,
  });

  final String? asset;
  final bool animateEntrance;

  @override
  Widget build(BuildContext context) {
    Widget content = SizedBox(
      width: 260,
      height: 260,
      child: asset == null ? null : SvgPicture.asset(asset!, fit: BoxFit.contain),
    );

    if (animateEntrance) {
      content = TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.96, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) => Opacity(
          opacity: scale,
          child: Transform.scale(scale: scale, child: child),
        ),
        child: content,
      );
    }
    return content;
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
        for (var i = 0; i < OnboardingCopy.slides.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: i == index ? 12 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index
                  ? AppColors.sufraRed
                  : AppColors.onboardingDotIdle,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ],
    );
  }
}
