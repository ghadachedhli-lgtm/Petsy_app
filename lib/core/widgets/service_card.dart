import 'package:flutter/material.dart';

import '../theme.dart';

class ServiceCard extends StatelessWidget {
  final String imageAsset;
  final Color tint;
  final String? iconAsset;
  final IconData fallbackIcon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final double height;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.imageAsset,
    required this.tint,
    this.iconAsset,
    required this.fallbackIcon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.heroCard),
      child: Material(
        color: tint.withValues(alpha: 0.16),
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  imageAsset,
                  fit: BoxFit.cover,
                  cacheWidth: 900,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, _, _) => Container(
                    color: tint.withValues(alpha: 0.22),
                    child: Center(
                      child: Icon(
                        fallbackIcon,
                        size: 48,
                        color: tint.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.68),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: iconAsset != null
                              ? Image.asset(
                                  iconAsset!,
                                  width: 24,
                                  height: 24,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Icon(
                                    fallbackIcon,
                                    size: 22,
                                    color: iconColor,
                                  ),
                                )
                              : Icon(fallbackIcon, size: 22, color: iconColor),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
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
