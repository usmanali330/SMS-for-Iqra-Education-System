import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';

class PaginationFooter extends StatelessWidget {
  final int loadedCount;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final VoidCallback? onRefresh;

  const PaginationFooter({
    super.key,
    required this.loadedCount,
    required this.totalCount,
    required this.hasMore,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (totalCount == 0 && !isLoadingMore) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: [
          Text(
            'Showing $loadedCount of $totalCount',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              if (onRefresh != null)
                OutlinedButton.icon(
                  onPressed: isLoadingMore ? null : onRefresh,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Refresh'),
                ),
              if (hasMore && onLoadMore != null)
                FilledButton.icon(
                  onPressed: isLoadingMore ? null : onLoadMore,
                  icon: isLoadingMore
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more, size: 18),
                  label: Text(isLoadingMore ? 'Loading...' : 'Load more'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
