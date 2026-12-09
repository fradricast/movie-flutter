import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/model/movie_video.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/shimmer_box.dart';

class VideoThumbnailCard extends StatelessWidget {
  final MovieVideo video;
  final VoidCallback onTap;

  const VideoThumbnailCard({
    super.key,
    required this.video,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardWidth = 236.0.w.clamp(210.0, 260.0);
    final radius = Dimensions.radius;

    return SizedBox(
      width: cardWidth,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: AppColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius - 1),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: video.thumbnailUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const ShimmerBox(
                          borderRadius: BorderRadius.zero,
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: AppColors.surfaceVariant,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.play_circle_outline_rounded,
                            color: AppColors.textMuted,
                            size: Dimensions.iconSizeLarge + 8,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.15),
                              Colors.black.withValues(alpha: 0.55),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: Dimensions.iconSizeMediumLarge + 4,
                          height: Dimensions.iconSizeMediumLarge + 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.background.withValues(alpha: 0.78),
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.7),
                              width: 1.2,
                            ),
                          ),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.textPrimary,
                            size: Dimensions.iconSizeLarge,
                          ),
                        ),
                      ),
                      if (video.type.isNotEmpty)
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              video.official
                                  ? 'Official ${video.type}'
                                  : video.type,
                              style: CinemaMetaFont.badge.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              video.name.isNotEmpty ? video.name : 'Watch Video',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CinemaBodyFont.smSemiBold.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
