import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/api/tmdb_image_helper.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/routes.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/screen/trailer_screen.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/widget.dart';

class MovieDetailArgs {
  final int movieId;
  final Movie? initialMovie;
  final String? heroTag;

  const MovieDetailArgs({
    required this.movieId,
    this.initialMovie,
    this.heroTag,
  });
}

class MovieDetailScreen extends StatelessWidget {
  final int movieId;
  final Movie? initialMovie;
  final String? heroTag;

  const MovieDetailScreen({
    super.key,
    required this.movieId,
    this.initialMovie,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    if (movieId <= 0) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const StateFeedbackView(
          icon: Icons.error_outline_rounded,
          accentColor: AppColors.error,
          title: 'Invalid movie',
          message: 'The selected movie identifier is invalid.',
        ),
      );
    }

    return _MovieDetailView(
      movieId: movieId,
      initialMovie: initialMovie,
      heroTag: heroTag ?? 'movie-poster-$movieId',
    );
  }
}

class _MovieDetailView extends StatefulWidget {
  final int movieId;
  final Movie? initialMovie;
  final String heroTag;

  const _MovieDetailView({
    required this.movieId,
    required this.initialMovie,
    required this.heroTag,
  });

  @override
  State<_MovieDetailView> createState() => _MovieDetailViewState();
}

class _MovieDetailViewState extends State<_MovieDetailView> {
  final ScrollController _scrollController = ScrollController();
  bool _overviewExpanded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<MovieDetailCubit>().onGetMovieDetail(widget.movieId);
    context.read<MovieReviewsCubit>().onGetMovieReviews(widget.movieId);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      context.read<MovieReviewsCubit>().onLoadMoreReviews();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _openTrailer(
    BuildContext context,
    MovieVideo video,
    String movieTitle,
    List<MovieVideo> allVideos,
  ) {
    Navigator.of(context).pushNamed(
      Routes.trailerScreen,
      arguments: TrailerScreenArgs(
        initialVideoKey: video.key,
        movieTitle: movieTitle,
        videos: allVideos,
      ),
    );
  }

  double _centeredHorizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    const maxReadable = 860.0;
    if (width > maxReadable) {
      return (width - maxReadable) / 2 + Dimensions.paddingHorizontalSize;
    }
    return Dimensions.paddingHorizontalSize;
  }

  @override
  Widget build(BuildContext context) {
    final horizontalInset = _centeredHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<MovieDetailCubit, MovieDetailState>(
        builder: (context, detailState) {
          if (detailState is MovieDetailFailed && detailState.detail == null) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: AppColors.background,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: StateFeedbackView(
                    icon: Icons.movie_filter_outlined,
                    accentColor: AppColors.error,
                    title: 'Could not load movie',
                    message: detailState.errorMessage ??
                        'Unable to retrieve primary information for this film.',
                    actionLabel: 'Retry',
                    onAction: () {
                      context
                          .read<MovieDetailCubit>()
                          .onGetMovieDetail(widget.movieId);
                      context
                          .read<MovieReviewsCubit>()
                          .onGetMovieReviews(widget.movieId);
                    },
                  ),
                ),
              ],
            );
          }

          final detail = detailState.detail;
          final title =
              detail?.title ?? widget.initialMovie?.title ?? 'Loading...';
          final backdropPath =
              detail?.backdropPath ?? widget.initialMovie?.backdropPath;
          final posterPath =
              detail?.posterPath ?? widget.initialMovie?.posterPath;
          final backdropUrl = TmdbImageHelper.instance.backdropUrl(
            backdropPath,
            preferredSize: 'w1280',
          );
          final posterUrl = TmdbImageHelper.instance.posterUrl(
            posterPath,
            preferredSize: 'w500',
          );
          final primaryTrailer = detailState.primaryTrailer;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              _buildBackdropSliverAppBar(
                context: context,
                title: title,
                backdropUrl: backdropUrl,
                primaryTrailer: primaryTrailer,
                allVideos: detailState.youtubeVideos,
              ),
              SliverToBoxAdapter(
                child: _buildPrimaryInfoSection(
                  context: context,
                  detailState: detailState,
                  title: title,
                  posterUrl: posterUrl,
                  horizontalInset: horizontalInset,
                ),
              ),
              if (detail != null) ...[
                SliverToBoxAdapter(
                  child: _buildOverviewAndFacts(
                    context,
                    detail,
                    horizontalInset,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildTrailersSection(
                    context,
                    detailState,
                    title,
                    horizontalInset,
                  ),
                ),
              ],
              ..._buildReviewsSlivers(context, horizontalInset),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBackdropSliverAppBar({
    required BuildContext context,
    required String title,
    required String? backdropUrl,
    required MovieVideo? primaryTrailer,
    required List<MovieVideo> allVideos,
  }) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final expandedHeight = (screenHeight * 0.36).clamp(240.0, 380.0);

    return SliverAppBar(
      pinned: true,
      expandedHeight: expandedHeight,
      backgroundColor: AppColors.background,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.65),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              size: Dimensions.iconSizeDefault + 2,
            ),
            color: AppColors.textPrimary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      actions: [
        if (primaryTrailer != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.65),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.5),
                ),
              ),
              child: IconButton(
                tooltip: 'Play Trailer',
                icon: Icon(
                  Icons.play_arrow_rounded,
                  size: Dimensions.iconSizeLarge - 2,
                ),
                color: AppColors.primary,
                onPressed: () =>
                    _openTrailer(context, primaryTrailer, title, allVideos),
              ),
            ),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (backdropUrl != null)
              CachedNetworkImage(
                imageUrl: backdropUrl,
                fit: BoxFit.cover,
                placeholder: (_, _) => const ShimmerBox(
                  borderRadius: BorderRadius.zero,
                ),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surfaceVariant,
                ),
              )
            else
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDark, AppColors.background],
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.posterOverlayGradient,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryInfoSection({
    required BuildContext context,
    required MovieDetailState detailState,
    required String title,
    required String? posterUrl,
    required double horizontalInset,
  }) {
    final detail = detailState.detail;
    final initial = widget.initialMovie;
    final voteAvg = detail?.voteAverage ?? initial?.voteAverage ?? 0.0;
    final voteCount = detail?.voteCount ?? initial?.voteCount ?? 0;
    final year = detail?.releaseYear ?? initial?.releaseYear;
    final runtime = detail?.formattedRuntime;
    final status = detail?.status;
    final tagline = detail?.tagline ?? '';
    final primaryTrailer = detailState.primaryTrailer;
    final isLoading = detailState is MovieDetailLoading && detail == null;
    final posterWidth = 112.0.w.clamp(100.0, 140.0);
    final posterHeight = posterWidth * 1.5;

    return Padding(
      padding: EdgeInsets.fromLTRB(horizontalInset, 4, horizontalInset, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Hero(
                tag: widget.heroTag,
                child: Container(
                  width: posterWidth,
                  height: posterHeight,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Dimensions.radius),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Dimensions.radius - 1),
                    child: posterUrl != null
                        ? CachedNetworkImage(
                            imageUrl: posterUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, _) => const ShimmerBox(
                              borderRadius: BorderRadius.zero,
                            ),
                            errorWidget: (_, _, _) => Container(
                              color: AppColors.surfaceVariant,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.movie_outlined,
                                color: AppColors.textMuted,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.surfaceVariant,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.movie_outlined,
                              color: AppColors.textMuted,
                              size: Dimensions.iconSizeLarge + 6,
                            ),
                          ),
                  ),
                ),
              ),
              SizedBox(width: Dimensions.marginSizeBetweenColumn + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (voteAvg > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: AppColors.secondary,
                              size: Dimensions.iconSizeSmall + 3,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              voteAvg.toStringAsFixed(1),
                              style: CinemaMetaFont.badge.copyWith(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (voteCount > 0) ...[
                              const SizedBox(width: 6),
                              Text(
                                '($voteCount)',
                                style: CinemaMetaFont.badge.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    SizedBox(height: Dimensions.marginBetweenInputTitleAndBox),
                    Text(
                      title,
                      style: CinemaDisplayFont.headlineMedium,
                    ),
                    if (tagline.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        tagline,
                        style: CinemaDisplayFont.taglineItalic,
                      ),
                    ],
                    SizedBox(height: Dimensions.heightSize * 0.85),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (year != null) _MetaPill(label: year),
                        if (runtime != null) _MetaPill(label: runtime),
                        if (status != null && status.isNotEmpty)
                          _MetaPill(label: status),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: Dimensions.marginBetweenInputBox),
          if (isLoading)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 44, width: double.infinity),
                SizedBox(height: 14),
                ShimmerBox(height: 16, width: 220),
                SizedBox(height: 8),
                ShimmerBox(height: 16, width: double.infinity),
                SizedBox(height: 6),
                ShimmerBox(height: 16, width: 260),
              ],
            )
          else ...[
            if (detail != null && detail.genres.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: detail.genres.map((g) {
                  return ActionChip(
                    label: Text(g.name),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: CinemaBodyFont.xsSemiBold.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(Dimensions.radius - 2),
                    ),
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        Routes.discoverMoviesScreen,
                        arguments: g,
                      );
                    },
                  );
                }).toList(growable: false),
              ),
              SizedBox(height: Dimensions.marginBetweenInputBox),
            ],
            SizedBox(
              width: double.infinity,
              height: Dimensions.buttonHeight,
              child: primaryTrailer != null
                  ? FilledButton.icon(
                      onPressed: () => _openTrailer(
                        context,
                        primaryTrailer,
                        title,
                        detailState.youtubeVideos,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radius),
                        ),
                      ),
                      icon: const Icon(Icons.play_circle_filled_rounded),
                      label: Text(
                        'Watch Official Trailer',
                        style: CinemaBodyFont.smSemiBold.copyWith(
                          color: AppColors.background,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : OutlinedButton.icon(
                      onPressed: null,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(Dimensions.radius),
                        ),
                      ),
                      icon: Icon(
                        Icons.videocam_off_outlined,
                        size: Dimensions.iconSizeDefault + 1,
                      ),
                      label: Text(
                        'No Trailer Available',
                        style: CinemaBodyFont.smMedium.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewAndFacts(
    BuildContext context,
    MovieDetail detail,
    double horizontalInset,
  ) {
    final overview = detail.overview;
    final isLong = overview.length > 240;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalInset,
        Dimensions.paddingVerticalSize * 0.9,
        horizontalInset,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(title: 'Synopsis'),
          SizedBox(height: Dimensions.heightSize * 0.85),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: Text(
              overview.isNotEmpty
                  ? overview
                  : 'No synopsis is currently available for this title.',
              maxLines: _overviewExpanded ? null : 4,
              overflow: _overviewExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
              style: CinemaBodyFont.baseRegular.copyWith(
                color: AppColors.textSecondary,
                fontSize: Dimensions.fontSizeSm + 1,
                height: 1.58,
              ),
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () =>
                  setState(() => _overviewExpanded = !_overviewExpanded),
              child: Text(
                _overviewExpanded ? 'Show less' : 'Read more',
                style: CinemaBodyFont.xsSemiBold.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
          SizedBox(height: Dimensions.marginSizeVertical),
          Container(
            padding: EdgeInsets.all(Dimensions.paddingSize * 0.8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(Dimensions.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _FactRow(
                  label: 'Release Date',
                  value: detail.releaseDate.isNotEmpty
                      ? detail.releaseDate
                      : 'Unknown',
                ),
                if (detail.formattedRuntime != null) ...[
                  const Divider(height: 18),
                  _FactRow(label: 'Runtime', value: detail.formattedRuntime!),
                ],
                if (detail.originalLanguage.isNotEmpty) ...[
                  const Divider(height: 18),
                  _FactRow(
                    label: 'Original Language',
                    value: detail.originalLanguage.toUpperCase(),
                  ),
                ],
                if (detail.formattedBudget != null) ...[
                  const Divider(height: 18),
                  _FactRow(label: 'Budget', value: detail.formattedBudget!),
                ],
                if (detail.formattedRevenue != null) ...[
                  const Divider(height: 18),
                  _FactRow(label: 'Box Office', value: detail.formattedRevenue!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrailersSection(
    BuildContext context,
    MovieDetailState detailState,
    String movieTitle,
    double horizontalInset,
  ) {
    final videos = detailState.youtubeVideos;
    final cardWidth = 236.0.w.clamp(210.0, 260.0);
    final railHeight = (cardWidth * 9 / 16) + 38.0;

    return Padding(
      padding: EdgeInsets.only(top: Dimensions.marginSizeVertical),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalInset),
            child: _SectionHeader(
              title: 'Trailers & Clips',
              trailing: videos.isNotEmpty ? '${videos.length}' : null,
            ),
          ),
          SizedBox(height: Dimensions.heightSize),
          if (videos.isNotEmpty)
            SizedBox(
              height: railHeight,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                scrollDirection: Axis.horizontal,
                itemCount: videos.length,
                separatorBuilder: (_, _) =>
                    SizedBox(width: Dimensions.marginSizeBetweenColumn),
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return VideoThumbnailCard(
                    video: video,
                    onTap: () =>
                        _openTrailer(context, video, movieTitle, videos),
                  );
                },
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalInset),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(Dimensions.paddingSize * 0.8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  detailState.videosError ??
                      'No YouTube trailers or clips are available for this movie.',
                  style: CinemaBodyFont.smRegular.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildReviewsSlivers(
    BuildContext context,
    double horizontalInset,
  ) {
    return [
      BlocBuilder<MovieReviewsCubit, MovieReviewsState>(
        builder: (context, reviewsState) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                Dimensions.paddingVerticalSize * 1.25,
                horizontalInset,
                Dimensions.heightSize,
              ),
              child: _SectionHeader(
                title: 'User Reviews',
                trailing: reviewsState.totalResults > 0
                    ? '${reviewsState.totalResults}'
                    : null,
              ),
            ),
          );
        },
      ),
      BlocBuilder<MovieReviewsCubit, MovieReviewsState>(
        builder: (context, reviewsState) {
          if (reviewsState is MovieReviewsInit ||
              reviewsState is MovieReviewsLoading) {
            return SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalInset,
                0,
                horizontalInset,
                Dimensions.paddingVerticalSize * 1.4,
              ),
              sliver: SliverList.separated(
                itemCount: 3,
                separatorBuilder: (_, _) =>
                    SizedBox(height: Dimensions.heightSize),
                itemBuilder: (_, _) => ShimmerBox(
                  height: 130,
                  borderRadius: BorderRadius.all(
                    Radius.circular(Dimensions.radiusLg),
                  ),
                ),
              ),
            );
          }

          if (reviewsState is MovieReviewsFailed) {
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 24),
                child: StateFeedbackView(
                  compact: true,
                  icon: Icons.rate_review_outlined,
                  accentColor: AppColors.error,
                  title: 'Unable to load reviews',
                  message: reviewsState.errorMessage ??
                      'Could not fetch user reviews right now.',
                  actionLabel: 'Retry Reviews',
                  onAction: () => context
                      .read<MovieReviewsCubit>()
                      .onGetMovieReviews(widget.movieId),
                ),
              ),
            );
          }

          if (reviewsState is MovieReviewsEmpty) {
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(4, 0, 4, 28),
                child: StateFeedbackView(
                  compact: true,
                  icon: Icons.forum_outlined,
                  accentColor: AppColors.secondary,
                  title: 'No user reviews yet',
                  message:
                      'Audience reviews for this movie have not been posted yet.',
                ),
              ),
            );
          }

          return SliverMainAxisGroup(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                sliver: SliverList.separated(
                  itemCount: reviewsState.reviews.length,
                  separatorBuilder: (_, _) =>
                      SizedBox(height: Dimensions.heightSize),
                  itemBuilder: (context, index) => ReviewCard(
                    review: reviewsState.reviews[index],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: PaginationFooter(
                  isLoadingMore: reviewsState.isLoadingMore,
                  hasMore: reviewsState.hasMore,
                  loadMoreError: reviewsState.loadMoreError,
                  endLabel: 'All reviews loaded',
                  onRetry: () =>
                      context.read<MovieReviewsCubit>().onLoadMoreReviews(),
                ),
              ),
            ],
          );
        },
      ),
    ];
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: CinemaDisplayFont.titleLarge,
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              trailing!,
              style: CinemaMetaFont.badge.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;

  const _MetaPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: CinemaMetaFont.badge.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final String value;

  const _FactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: CinemaBodyFont.smMedium.copyWith(
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: CinemaMetaFont.badge.copyWith(
              color: AppColors.textPrimary,
              fontSize: Dimensions.fontSizeSm - 1,
            ),
          ),
        ),
      ],
    );
  }
}
