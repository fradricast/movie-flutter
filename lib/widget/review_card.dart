import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movies_test/api/tmdb_image_helper.dart';
import 'package:movies_test/model/movie_review.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class ReviewCard extends StatefulWidget {
  final MovieReview review;

  const ReviewCard({super.key, required this.review});

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = TmdbImageHelper.instance.avatarUrl(
      widget.review.authorDetails.avatarPath,
    );
    final rating = widget.review.authorDetails.rating;
    final content = widget.review.content;
    final isLong = content.length > 220;
    final dateLabel = _formatDate(widget.review.createdAt);

    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(Dimensions.radiusLg),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ReviewerAvatar(
                name: widget.review.displayName,
                avatarUrl: avatarUrl,
              ),
              SizedBox(width: Dimensions.widthSize),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.review.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CinemaBodyFont.smSemiBold.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.1,
                      ),
                    ),
                    if (dateLabel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        dateLabel,
                        style: CinemaMetaFont.badge.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (rating != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: Dimensions.iconSizeSmall + 2,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating == rating.roundToDouble()
                            ? '${rating.toInt()}/10'
                            : '${rating.toStringAsFixed(1)}/10',
                        style: CinemaMetaFont.badge.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: Dimensions.heightSize),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Text(
              content.isNotEmpty ? content : 'No written commentary.',
              maxLines: _expanded ? null : 5,
              overflow:
                  _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: CinemaBodyFont.smRegular.copyWith(
                color: AppColors.textSecondary,
                height: 1.58,
              ),
            ),
          ),
          if (isLong) ...[
            SizedBox(height: Dimensions.marginBetweenInputTitleAndBox),
            GestureDetector(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? 'Show less' : 'Read full review',
                style: CinemaBodyFont.xsSemiBold.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = date.toLocal();
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }
}

class _ReviewerAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;

  const _ReviewerAvatar({
    required this.name,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    final size = Dimensions.iconSizeMediumLarge;
    if (avatarUrl == null) {
      return _MonogramCircle(initial: initial, size: size);
    }

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: CachedNetworkImage(
          imageUrl: avatarUrl!,
          fit: BoxFit.cover,
          placeholder: (_, _) => _MonogramCircle(initial: initial, size: size),
          errorWidget: (_, _, _) =>
              _MonogramCircle(initial: initial, size: size),
        ),
      ),
    );
  }
}

class _MonogramCircle extends StatelessWidget {
  final String initial;
  final double size;

  const _MonogramCircle({required this.initial, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceVariant,
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: CinemaBodyFont.smSemiBold.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
