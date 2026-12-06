import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Sky-blue blob + ring + floating icons + picture (Figma "Frame 1").
class OnboardingHero extends StatelessWidget {
  final String imageAsset;
  final double imageTop; // distance from the hero top (below status bar), Figma values
  final double imageHeight;
  final bool fadeBottom; // soft fade of the picture bottom edge (dog picture)

  const OnboardingHero({
    super.key,
    required this.imageAsset,
    required this.imageTop,
    required this.imageHeight,
    this.fadeBottom = false,
  });

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 450 + pad,
      width: double.infinity,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        Widget picture = Image.asset(
          imageAsset,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              const Icon(Icons.pets, size: 120, color: Colors.white),
        );
        if (fadeBottom) {
          picture = ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black, Colors.black, Colors.transparent],
              stops: [0, 0.72, 1],
            ).createShader(rect),
            child: picture,
          );
        }
        return Stack(
          children: [
            Positioned.fill(
              child: ClipPath(clipper: _BlobClipper(), child: Container(color: AppColors.sky)),
            ),
            Positioned(
              left: (w - 260) / 2,
              top: pad + 90,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: pad + imageTop,
              left: 0,
              right: 0,
              height: imageHeight,
              child: picture,
            ),
            Positioned(
              left: w * 0.43,
              top: pad + 84,
              child: const _FloatIcon(Icons.add_circle_outline),
            ),
            Positioned(
              left: w * 0.15,
              top: pad + 137,
              child: const _FloatIcon(Icons.content_cut),
            ),
            Positioned(
              left: w * 0.71,
              top: pad + 120,
              child: const _FloatIcon(Icons.favorite_border),
            ),
            Positioned(
              left: 32,
              top: pad + 32,
              child: const _LogoChip(),
            ),
          ],
        );
      }),
    );
  }
}

class _FloatIcon extends StatelessWidget {
  final IconData icon;
  const _FloatIcon(this.icon);

  @override
  Widget build(BuildContext context) => Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, size: 24, color: AppColors.ink),
      );
}

class LogoChip extends StatelessWidget {
  const LogoChip({super.key});
  @override
  Widget build(BuildContext context) => const _LogoChip();
}

class _LogoChip extends StatelessWidget {
  const _LogoChip();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.skyLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'Petsy',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
      );
}

class _BlobClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.08, h * 0.96, w * 0.28, h * 0.86)
      ..quadraticBezierTo(w * 0.42, h * 0.78, w * 0.55, h * 0.92)
      ..quadraticBezierTo(w * 0.66, h * 1.02, w * 0.78, h * 0.92)
      ..quadraticBezierTo(w * 0.88, h * 0.84, w, h * 0.9)
      ..lineTo(w, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
