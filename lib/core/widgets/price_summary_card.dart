import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme.dart';
import '../utils/formatters.dart';

class PriceSummaryCard extends StatelessWidget {
  final String primaryLabel;
  final double primaryAmountTnd;
  final String? extraLabel;
  final double extraAmountTnd;
  final double totalTnd;

  const PriceSummaryCard({
    super.key,
    required this.primaryLabel,
    required this.primaryAmountTnd,
    this.extraLabel,
    this.extraAmountTnd = 0,
    required this.totalTnd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RowItem(
            label: primaryLabel,
            value: formatCurrency(primaryAmountTnd),
          ),
          if (extraLabel != null && extraAmountTnd > 0) ...[
            const SizedBox(height: 8),
            _RowItem(label: extraLabel!, value: formatCurrency(extraAmountTnd)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                AppStrings.totalLabel,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                formatCurrency(totalTnd),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
