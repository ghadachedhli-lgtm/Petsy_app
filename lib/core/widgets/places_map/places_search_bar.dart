import 'package:flutter/material.dart';
import '../../theme.dart';

class PlacesSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onBack;

  const PlacesSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 4,
      shadowColor: const Color(0x26000000),
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            if (onBack != null)
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                color: AppColors.ink,
                onPressed: onBack,
                tooltip: 'Back',
              )
            else
              const Padding(
                padding: EdgeInsets.only(left: 12, right: 6),
                child: Icon(Icons.search, size: 20, color: AppColors.inkSecondary),
              ),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.inkSecondary,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) {
                if (value.text.isEmpty) {
                  return onBack != null
                      ? const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(
                            Icons.search,
                            size: 20,
                            color: AppColors.inkSecondary,
                          ),
                        )
                      : const SizedBox(width: 8);
                }
                return IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  color: AppColors.inkSecondary,
                  onPressed: onClear,
                  tooltip: 'Clear search',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
