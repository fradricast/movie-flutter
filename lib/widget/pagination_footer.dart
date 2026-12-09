import 'package:flutter/material.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class PaginationFooter extends StatelessWidget {
  final bool isLoadingMore;
  final bool hasMore;
  final String? loadMoreError;
  final VoidCallback onRetry;
  final String endLabel;

  const PaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onRetry,
    this.loadMoreError,
    this.endLabel = 'End of catalog',
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Dimensions.paddingVerticalSize),
        child: Center(
          child: SizedBox(
            width: Dimensions.iconSizeLarge,
            height: Dimensions.iconSizeLarge,
            child: const CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (loadMoreError != null && loadMoreError!.isNotEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingHorizontalSize,
          vertical: Dimensions.paddingVerticalSize * 0.8,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(Dimensions.radius),
            border: Border.all(
              color: AppColors.error.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: Dimensions.iconSizeDefault + 2,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  loadMoreError!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: CinemaBodyFont.xsRegular.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
                child: Text(
                  'Retry',
                  style: CinemaBodyFont.smSemiBold.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!hasMore) {
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.paddingVerticalSize,
          horizontal: Dimensions.paddingHorizontalSize,
        ),
        child: Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                endLabel.toUpperCase(),
                style: CinemaMetaFont.eyebrow,
              ),
            ),
            const Expanded(child: Divider(color: AppColors.border)),
          ],
        ),
      );
    }

    return SizedBox(height: Dimensions.heightSize);
  }
}
