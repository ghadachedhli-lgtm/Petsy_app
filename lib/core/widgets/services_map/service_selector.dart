import 'package:flutter/material.dart';

import '../../../data/models/service_type.dart';
import '../../l10n/app_strings.dart';
import '../../theme.dart';

class ServiceSelector extends StatelessWidget {
  final ServiceType? selected;
  final ValueChanged<ServiceType?> onChanged;
  final GlobalKey<PopupMenuButtonState<ServiceType?>>? menuKey;

  const ServiceSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.menuKey,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 4,
      shadowColor: const Color(0x26000000),
      borderRadius: BorderRadius.circular(26),
      child: PopupMenuButton<ServiceType?>(
        key: menuKey,
        initialValue: selected,
        onSelected: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        itemBuilder: (context) => [
          for (final s in ServiceType.values)
            PopupMenuItem<ServiceType?>(
              value: s,
              child: Row(
                children: [
                  Image.asset(
                    s.pinAsset,
                    width: 26,
                    height: 26,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    s.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          if (selected != null) ...[
            const PopupMenuDivider(),
            const PopupMenuItem<ServiceType?>(
              value: null,
              child: Row(
                children: [
                  Icon(Icons.clear, size: 18, color: AppColors.inkSecondary),
                  SizedBox(width: 10),
                  Text(
                    'Clear selection',
                    style: TextStyle(color: AppColors.inkSecondary),
                  ),
                ],
              ),
            ),
          ],
        ],
        child: Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: selected != null ? selected!.pinColor : AppColors.line,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected != null) ...[
                Image.asset(
                  selected!.pinAsset,
                  width: 22,
                  height: 22,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                selected?.label ?? AppStrings.selectServicePlaceholder,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: selected != null
                      ? AppColors.ink
                      : AppColors.inkSecondary,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
