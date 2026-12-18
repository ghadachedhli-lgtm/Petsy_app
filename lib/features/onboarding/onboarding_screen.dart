import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../data/models/service_type.dart';
import '../home/home_shell.dart';

// ---------------------------------------------------------------------------
// Tunable onboarding constants (timings, curves, lobe geometry, colors)
// ---------------------------------------------------------------------------
const _kTransitionDuration = Duration(milliseconds: 950);
const _kPage1PhotoAsset = 'lib/assets/onboarding/onboarding_1.jpeg';
const _kPage2PhotoAsset = 'lib/assets/onboarding/onboarding_2.png';
const String kHasSeenOnboardingKey = 'hasSeenOnboarding';

// Photo area valley y as a fraction of the photo container height (above sheet)
const _kPage1ValleyFraction = 0.77;
const _kPage2ValleyFraction = 0.79;
const _kLobeOvershootPx = 18.0;
const _kPhotoShiftPx = 24.0;
const _kTextSlidePx = 24.0;

// 6 lobes: (startXFraction, endXFraction, depthPx on 844-tall reference)
class _LobeSpec {
  final double x0;
  final double x1;
  final double depth;
  const _LobeSpec(this.x0, this.x1, this.depth);
}

const List<_LobeSpec> _kPage1Lobes = [
  _LobeSpec(0.00, 0.14, 52),
  _LobeSpec(0.14, 0.28, 30),
  _LobeSpec(0.28, 0.44, 56),
  _LobeSpec(0.44, 0.62, 24),
  _LobeSpec(0.62, 0.84, 86),
  _LobeSpec(0.84, 1.00, 58),
];

const List<_LobeSpec> _kPage2Lobes = [
  _LobeSpec(0.00, 0.18, 48),
  _LobeSpec(0.18, 0.36, 78),
  _LobeSpec(0.36, 0.54, 44),
  _LobeSpec(0.54, 0.72, 26),
  _LobeSpec(0.72, 0.86, 46),
  _LobeSpec(0.86, 1.00, 22),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _precached = false;
  bool _tapAnimating = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: _kTransitionDuration,
      value: 0.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      precacheImage(const AssetImage(_kPage1PhotoAsset), context);
      precacheImage(const AssetImage(_kPage2PhotoAsset), context);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _animateTo(double target) async {
    if (_tapAnimating) return;
    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.value = target;
      return;
    }
    _tapAnimating = true;
    try {
      await _ctrl.animateTo(
        target,
        duration: _kTransitionDuration,
        curve: Curves.easeInOutCubic,
      );
    } finally {
      _tapAnimating = false;
    }
  }

  void _onDragUpdate(DragUpdateDetails details, double screenWidth) {
    if (_tapAnimating) return;
    final delta = -details.delta.dx / screenWidth;
    _ctrl.value = (_ctrl.value + delta).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details, double screenWidth) {
    if (_tapAnimating) return;
    final vx = details.primaryVelocity ?? 0.0;
    final vNorm = -vx / screenWidth;

    double target;
    if (vNorm.abs() > 0.35) {
      target = vNorm > 0 ? 1.0 : 0.0;
    } else {
      target = _ctrl.value >= 0.5 ? 1.0 : 0.0;
    }

    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.value = target;
      return;
    }

    const spring = SpringDescription(
      mass: 1.0,
      stiffness: 220.0,
      damping: 24.0,
    );
    final sim = SpringSimulation(spring, _ctrl.value, target, vNorm);
    _ctrl.animateWith(sim);
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHasSeenOnboardingKey, true);
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final topPad = media.padding.top;
    final reduceMotion = media.disableAnimations;
    final sheetHeight = (size.height * 0.31).clamp(212.0, 265.0);
    final photoAreaHeight = size.height - topPad - sheetHeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragUpdate: (d) => _onDragUpdate(d, size.width),
          onHorizontalDragEnd: (d) => _onDragEnd(d, size.width),
          child: Stack(
            children: [
              // 1. Top sky-blue status bar band (#97D4F1)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: topPad,
                child: const ColoredBox(color: AppColors.sky),
              ),

              // 2. Full-bleed photos clipped by persistent morphing scalloped clipper
              Positioned(
                top: topPad,
                left: 0,
                right: 0,
                height: photoAreaHeight,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final t = _ctrl.value;
                    final p1Opacity = (1.0 - t * 1.4).clamp(0.0, 1.0);
                    final p2Opacity = ((t - 0.15) / 0.85).clamp(0.0, 1.0);
                    final p1Shift = reduceMotion ? 0.0 : t * _kPhotoShiftPx;
                    final p2Shift = reduceMotion
                        ? 0.0
                        : -(1.0 - t) * _kPhotoShiftPx;
                    final p2Scale = reduceMotion
                        ? 1.0
                        : lerpDouble(1.08, 1.0, t)!;

                    return ClipPath(
                      clipper: _ScallopedPhotoClipper(
                        t: t,
                        reduceMotion: reduceMotion,
                        scaleFactor: (size.height / 844.0).clamp(0.75, 1.25),
                      ),
                      child: RepaintBoundary(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Base color so clipped area is never empty
                            const ColoredBox(color: Color(0xFFE6E6E4)),
                            if (p1Opacity > 0.01)
                              Opacity(
                                opacity: p1Opacity,
                                child: Transform.translate(
                                  offset: Offset(0, p1Shift),
                                  child: Image.asset(
                                    _kPage1PhotoAsset,
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0, -0.20),
                                    filterQuality: FilterQuality.high,
                                    gaplessPlayback: true,
                                  ),
                                ),
                              ),
                            if (p2Opacity > 0.01)
                              Opacity(
                                opacity: p2Opacity,
                                child: Transform.translate(
                                  offset: Offset(0, p2Shift),
                                  child: Transform.scale(
                                    scale: p2Scale,
                                    child: Image.asset(
                                      _kPage2PhotoAsset,
                                      fit: BoxFit.cover,
                                      alignment: const Alignment(0, -0.15),
                                      filterQuality: FilterQuality.high,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                                ),
                              ),
                            // Subtle top gradient scrim for Skip contrast
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: 84,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.28),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // 3 static icon bubbles on Page 2 (pop in 55% -> 90%, staggered 70ms)
                            if (t > 0.50)
                              _Page2IconBubbles(
                                t: t,
                                reduceMotion: reduceMotion,
                                areaWidth: size.width,
                                areaHeight: photoAreaHeight,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 3. Shared-element morphing Logo ("Petsy") + Solid White Paw + Skip
              Positioned(
                top: topPad,
                left: 0,
                right: 0,
                height: photoAreaHeight,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final t = _ctrl.value;
                    final w = size.width;
                    final h = photoAreaHeight;

                    // Text "Petsy" position & fontSize morph along an arc
                    final arcLift = reduceMotion
                        ? 0.0
                        : -18.0 * math.sin(t * math.pi);
                    final textLeft = lerpDouble(w * 0.26, 20.0, t)!;
                    final textTop = lerpDouble(h * 0.30, 16.0, t)! + arcLift;
                    final fontSize = lerpDouble(34.0, 17.0, t)!;
                    final boxOpacity = ((t - 0.60) / 0.40).clamp(0.0, 1.0);

                    // Solid white paw morph from right of "Petsy" to top-right
                    final pawLeft = lerpDouble(w * 0.26 + 96.0, w - 58.0, t)!;
                    final pawTop = lerpDouble(h * 0.30 - 16.0, 48.0, t)!;
                    final pawSize = lerpDouble(42.0, 32.0, t)!;
                    final pawAngle = lerpDouble(-0.12, 0.10, t)!;

                    return RepaintBoundary(
                      child: Stack(
                        children: [
                          Positioned(
                            left: textLeft,
                            top: textTop,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: lerpDouble(0, 8, boxOpacity)!,
                                vertical: lerpDouble(0, 3, boxOpacity)!,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.88 * boxOpacity,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                AppStrings.appName,
                                style: TextStyle(
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                  letterSpacing: -0.5,
                                  height: 1.05,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: pawLeft,
                            top: pawTop,
                            child: Transform.rotate(
                              angle: pawAngle,
                              child: CustomPaint(
                                size: Size(pawSize, pawSize),
                                painter: const _WhitePawPainter(),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 14,
                            top: 8,
                            child: TextButton(
                              onPressed: _completeOnboarding,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.ink,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.72,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                shape: const StadiumBorder(),
                                minimumSize: const Size(44, 34),
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              child: const Text('Skip'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // 4. Bottom white sheet content (indicator, headline, subtitle, buttons)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: sheetHeight,
                child: SafeArea(
                  top: false,
                  child: AnimatedBuilder(
                    animation: _ctrl,
                    builder: (context, _) {
                      final t = _ctrl.value;
                      final isPage2 = t >= 0.5;

                      // Page 1 text exits 0.0 -> 0.40
                      final p1TextProg = (t / 0.40).clamp(0.0, 1.0);
                      final p1Opacity = (1.0 - p1TextProg).clamp(0.0, 1.0);
                      final p1Slide = reduceMotion
                          ? 0.0
                          : -_kTextSlidePx * p1TextProg;

                      // Page 2 text enters 0.40 -> 0.85, staggered 60ms (head then sub)
                      double p2Curve(double start) {
                        if (reduceMotion) return t;
                        final raw = ((t - start) / 0.38).clamp(0.0, 1.0);
                        return Curves.easeOutCubic.transform(raw);
                      }

                      final p2HeadProg = p2Curve(0.40);
                      final p2SubProg = p2Curve(0.47);

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TwoDotIndicator(progress: t),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Stack(
                                alignment: Alignment.topLeft,
                                children: [
                                  if (p1Opacity > 0.01)
                                    Opacity(
                                      opacity: p1Opacity,
                                      child: Transform.translate(
                                        offset: Offset(0, p1Slide),
                                        child: const _PageCopy(
                                          headline: 'Smart\nPet Care',
                                          subtitle: 'All your pet’s needs, made smarter and easier.',
                                        ),
                                      ),
                                    ),
                                  if (t > 0.38)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Opacity(
                                          opacity: p2HeadProg,
                                          child: Transform.translate(
                                            offset: Offset(
                                              0,
                                              reduceMotion
                                                  ? 0
                                                  : _kTextSlidePx *
                                                        (1.0 - p2HeadProg),
                                            ),
                                            child: const _HeadlineText(
                                              'Everything\nyour pet needs',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Opacity(
                                          opacity: p2SubProg,
                                          child: Transform.translate(
                                            offset: Offset(
                                              0,
                                              reduceMotion
                                                  ? 0
                                                  : _kTextSlidePx *
                                                        (1.0 - p2SubProg),
                                            ),
                                            child: const _SubtitleText(
                                              'Find a vet, book grooming or meet a trusted\npet sitter.',
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOut,
                                  width: isPage2 ? 64 : 0,
                                  height: 54,
                                  child: isPage2
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            right: 10,
                                          ),
                                          child: OutlinedButton(
                                            onPressed: () => _animateTo(0.0),
                                            style: OutlinedButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              shape: const CircleBorder(),
                                              side: const BorderSide(
                                                color: AppColors.line,
                                                width: 1.5,
                                              ),
                                              backgroundColor:
                                                  AppColors.surfaceMuted,
                                            ),
                                            child: const Icon(
                                              Icons.arrow_back_rounded,
                                              color: AppColors.ink,
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                                Expanded(
                                  child: SizedBox(
                                    height: 54,
                                    child: FilledButton(
                                      onPressed: isPage2
                                          ? _completeOnboarding
                                          : () => _animateTo(1.0),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.ink,
                                        foregroundColor: AppColors.inkInverse,
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: const BoxDecoration(
                                              color: AppColors.blue,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.pets_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ),
                                          Expanded(
                                            child: AnimatedSwitcher(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              child: Text(
                                                isPage2
                                                    ? 'Get started'
                                                    : 'Next',
                                                key: ValueKey(isPage2),
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 36,
                                            child: Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 19,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Page2IconBubbles extends StatelessWidget {
  final double t;
  final bool reduceMotion;
  final double areaWidth;
  final double areaHeight;

  const _Page2IconBubbles({
    required this.t,
    required this.reduceMotion,
    required this.areaWidth,
    required this.areaHeight,
  });

  double _popScale(double start) {
    if (reduceMotion) return t >= 0.5 ? 1.0 : 0.0;
    final raw = ((t - start) / 0.28).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final s1 = _popScale(0.55);
    final s2 = _popScale(0.62);
    final s3 = _popScale(0.69);

    return Stack(
      children: [
        Positioned(
          left: areaWidth * 0.43,
          top: areaHeight * 0.14,
          child: Transform.scale(
            scale: s1,
            child: _BubbleIcon(
              icon: Icons.add_rounded,
              color: ServiceType.vet.pinColor,
            ),
          ),
        ),
        Positioned(
          left: areaWidth * 0.14,
          top: areaHeight * 0.34,
          child: Transform.scale(
            scale: s2,
            child: _BubbleIcon(
              icon: ServiceType.grooming.selectorIcon,
              color: ServiceType.grooming.pinColor,
            ),
          ),
        ),
        Positioned(
          right: areaWidth * 0.16,
          top: areaHeight * 0.26,
          child: Transform.scale(
            scale: s3,
            child: _BubbleIcon(
              icon: Icons.pets_rounded,
              color: ServiceType.petSitting.pinColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _BubbleIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _BubbleIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}

class _TwoDotIndicator extends StatelessWidget {
  final double progress;

  const _TwoDotIndicator({required this.progress});

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    final w0 = lerpDouble(22.0, 6.0, t)!;
    final w1 = lerpDouble(6.0, 22.0, t)!;
    final c0 = Color.lerp(AppColors.ink, AppColors.line, t)!;
    final c1 = Color.lerp(AppColors.line, AppColors.ink, t)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: w0,
          height: 6,
          decoration: BoxDecoration(
            color: c0,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: w1,
          height: 6,
          decoration: BoxDecoration(
            color: c1,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    );
  }
}

class _PageCopy extends StatelessWidget {
  final String headline;
  final String subtitle;

  const _PageCopy({required this.headline, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeadlineText(headline),
        const SizedBox(height: 8),
        _SubtitleText(subtitle),
      ],
    );
  }
}

class _HeadlineText extends StatelessWidget {
  final String text;
  const _HeadlineText(this.text);

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        maxLines: 2,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.15,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

class _SubtitleText extends StatelessWidget {
  final String text;
  const _SubtitleText(this.text);

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width * 0.85;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 13.5,
          height: 1.4,
          color: AppColors.inkSecondary,
        ),
      ),
    );
  }
}

class _ScallopedPhotoClipper extends CustomClipper<Path> {
  final double t;
  final bool reduceMotion;
  final double scaleFactor;

  const _ScallopedPhotoClipper({
    required this.t,
    required this.reduceMotion,
    required this.scaleFactor,
  });

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final yv = h * lerpDouble(_kPage1ValleyFraction, _kPage2ValleyFraction, t)!;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, yv);

    // Draw lobes from right to left so path closes cleanly at (0, yv) -> (0, 0)
    for (var i = _kPage1Lobes.length - 1; i >= 0; i--) {
      final l1 = _kPage1Lobes[i];
      final l2 = _kPage2Lobes[i];

      // Stagger each lobe left-to-right (~40ms equivalent along 0..1 timeline)
      final stagger = i * 0.04;
      final localT = ((t - stagger) / (1.0 - stagger)).clamp(0.0, 1.0);

      double x0;
      double x1;
      double depth;
      if (reduceMotion) {
        x0 = lerpDouble(l1.x0, l2.x0, t)! * w;
        x1 = lerpDouble(l1.x1, l2.x1, t)! * w;
        depth = lerpDouble(l1.depth, l2.depth, t)! * scaleFactor;
      } else {
        final stretch = math.sin(localT * math.pi) * _kLobeOvershootPx;
        final springT = localT < 0.5
            ? Curves.easeInCubic.transform(localT * 2.0) * 0.5
            : 0.5 +
                  Curves.elasticOut.transform(
                        ((localT - 0.5) * 2.0).clamp(0.0, 1.0),
                      ) *
                      0.5;
        x0 = lerpDouble(l1.x0, l2.x0, localT)! * w;
        x1 = lerpDouble(l1.x1, l2.x1, localT)! * w;
        depth =
            (lerpDouble(l1.depth, l2.depth, springT)! + stretch) * scaleFactor;
      }

      final bottom = (yv + depth).clamp(yv, h);
      final yc = yv + (bottom - yv) / 0.75;
      path.cubicTo(x1, yc, x0, yc, x0, yv);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _ScallopedPhotoClipper old) =>
      old.t != t ||
      old.reduceMotion != reduceMotion ||
      old.scaleFactor != scaleFactor;
}

class _WhitePawPainter extends CustomPainter {
  const _WhitePawPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 64.0;
    final sy = size.height / 64.0;
    final paint = Paint()..color = Colors.white;

    void toe(double cx, double cy, double rx, double ry, double angle) {
      canvas.save();
      canvas.translate(cx * sx, cy * sy);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: rx * 2 * sx,
          height: ry * 2 * sy,
        ),
        paint,
      );
      canvas.restore();
    }

    toe(16, 24, 6, 8, -0.31);
    toe(28, 14, 5.5, 7.5, -0.10);
    toe(41, 15, 5.5, 7.5, 0.14);
    toe(51, 26, 6, 8, 0.35);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(32 * sx, 39 * sy),
        width: 30 * sx,
        height: 22 * sy,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _WhitePawPainter oldDelegate) => false;
}
