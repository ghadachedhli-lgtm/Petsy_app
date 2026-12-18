import 'package:flutter/material.dart';

import '../../../data/models/service_type.dart';
import '../../theme.dart';

/// Displays the exact Figma PNG pin for [serviceType] at 52x52 logical pixels,
/// anchored and scaled around the bottom tip (50% x, 94.4% y).
class ServicePin extends StatelessWidget {
  static const double pinSize = 52.0;
  static const double tipX = 26.0;
  static const double tipY = 52.0 * 0.944; // 49.088

  final ServiceType serviceType;
  final String placeName;
  final bool selected;
  final bool show24Badge;
  final VoidCallback? onTap;

  const ServicePin({
    super.key,
    required this.serviceType,
    required this.placeName,
    this.selected = false,
    this.show24Badge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '${serviceType.label}: $placeName',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: pinSize,
          height: pinSize,
          child: AnimatedScale(
            scale: selected ? 1.25 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: const Alignment(0, 0.888),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Image.asset(
                    serviceType.pinAsset,
                    width: pinSize,
                    height: pinSize,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                  ),
                ),
                if (show24Badge && serviceType == ServiceType.vet)
                  Positioned(
                    right: 4,
                    top: 2,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.vetBlue,
                          width: 1.5,
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          '24',
                          style: TextStyle(
                            fontSize: 7.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.vetBlue,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
