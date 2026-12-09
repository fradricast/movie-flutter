import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movies_test/api/tmdb_image_helper.dart';
import 'package:movies_test/model/movie.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/shimmer_box.dart';

class MoviePosterCard extends StatefulWidget {
  final Movie movie;
  final String heroTag;
  final VoidCallback onTap;

  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.heroTag,
    required this.onTap,
  });

  @override
  State<MoviePosterCard> createState() => _MoviePosterCardState();
}

class _MoviePosterCardState extends State<MoviePosterCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final posterUrl = TmdbImageHelper.instance.posterUrl(
      widget.movie.posterPath,
      preferredSize: 'w342',
    );
    final rating = widget.movie.voteAverage;
    final year = widget.movie.releaseYear;
    final radius = Dimensions.radius;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: widget.heroTag,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(
                      color: AppColors.border,
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius - 1),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (posterUrl != null)
                          CachedNetworkImage(
                            imageUrl: posterUrl,
                            fit: BoxFit.cover,
                            fadeInDuration: const Duration(milliseconds: 220),
                            placeholder: (_, _) => const ShimmerBox(
                              borderRadius: BorderRadius.zero,
                            ),
                            errorWidget: (_, _, _) => _PosterPlaceholder(
                              title: widget.movie.title,
                            ),
                          )
                        else
                          _PosterPlaceholder(title: widget.movie.title),
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.transparent,
                                  AppColors.background.withValues(alpha: 0.65),
                                ],
                                stops: const [0.0, 0.65, 1.0],
                              ),
                            ),
                          ),
                        ),
                        if (rating > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.82,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.4,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: Dimensions.iconSizeSmall + 1,
                                    color: AppColors.secondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    rating.toStringAsFixed(1),
                                    style: CinemaMetaFont.badge.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: Dimensions.marginBetweenInputTitleAndBox),
            Text(
              widget.movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: CinemaBodyFont.smSemiBold.copyWith(
                color: AppColors.textPrimary,
                letterSpacing: -0.1,
                height: 1.25,
              ),
            ),
            if (year != null) ...[
              const SizedBox(height: 2),
              Text(
                year,
                style: CinemaMetaFont.badge.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  final String title;

  const _PosterPlaceholder({required this.title});

  @override
  Widget build(BuildContext context) {
    final initials = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surfaceVariant, AppColors.surface],
        ),
      ),
      padding: EdgeInsets.all(Dimensions.paddingSize * 0.7),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: Dimensions.iconSizeMediumLarge,
            height: Dimensions.iconSizeMediumLarge,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.background.withValues(alpha: 0.6),
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: initials.isNotEmpty
                ? Text(
                    initials,
                    style: CinemaDisplayFont.titleMedium.copyWith(
                      color: AppColors.primary,
                    ),
                  )
                : Icon(
                    Icons.movie_outlined,
                    color: AppColors.textMuted,
                    size: Dimensions.iconSizeDefault,
                  ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: CinemaBodyFont.xsMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
