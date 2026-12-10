import 'package:flutter/material.dart';
import '../../theme.dart';
import 'filter_chips_row.dart';

class ResultsSheet<T, F> extends StatelessWidget {
  final String title;
  final List<T> items;
  final bool loading;
  final String? error;
  final String emptyMessage;
  final VoidCallback onRetry;
  final List<FilterOption<F>> filterOptions;
  final F selectedFilter;
  final ValueChanged<F> onFilterSelected;
  final Widget Function(BuildContext context, T item) itemBuilder;

  const ResultsSheet({
    super.key,
    required this.title,
    required this.items,
    required this.loading,
    required this.error,
    required this.emptyMessage,
    required this.onRetry,
    required this.filterOptions,
    required this.selectedFilter,
    required this.onFilterSelected,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.40,
      minChildSize: 0.16,
      maxChildSize: 0.86,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, -2)),
          ],
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                if (!loading && error == null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.skyLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${items.length} found',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            FilterChipsRow<F>(
              options: filterOptions,
              selected: selectedFilter,
              onSelected: onFilterSelected,
            ),
            const SizedBox(height: 14),
            ..._buildContent(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context) {
    if (loading) {
      return const [
        Padding(
          padding: EdgeInsets.all(28),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (error != null) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(error!, style: const TextStyle(color: AppColors.danger)),
        ),
        OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
      ];
    }
    if (items.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: Column(
            children: [
              const Icon(Icons.search_off_rounded, size: 40, color: AppColors.inkSecondary),
              const SizedBox(height: 8),
              Text(
                emptyMessage,
                style: const TextStyle(
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    return [for (final item in items) itemBuilder(context, item)];
  }
}
