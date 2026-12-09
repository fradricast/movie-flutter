import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/routes.dart';
import 'package:movies_test/model/model.dart';
import 'package:movies_test/screen/movie_detail_screen.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/widget.dart';

class DiscoverMoviesScreen extends StatefulWidget {
  final Genre genre;

  const DiscoverMoviesScreen({super.key, required this.genre});

  @override
  State<DiscoverMoviesScreen> createState() => _DiscoverMoviesScreenState();
}

class _DiscoverMoviesScreenState extends State<DiscoverMoviesScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<DiscoverMoviesCubit>().onGetDiscoverMovies(
          genreId: widget.genre.id,
        );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 320) {
      context.read<DiscoverMoviesCubit>().onLoadMoreMovies();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  double _centeredHorizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width > Dimensions.contentMaxWidth) {
      return (width - Dimensions.contentMaxWidth) / 2 +
          Dimensions.paddingHorizontalSize;
    }
    return Dimensions.paddingHorizontalSize * 0.85;
  }

  @override
  Widget build(BuildContext context) {
    final horizontalInset = _centeredHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DiscoverMoviesCubit, DiscoverMoviesState>(
        builder: (context, state) {
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: () =>
                context.read<DiscoverMoviesCubit>().onRefreshMovies(),
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 118.0.h.clamp(108.0, 136.0),
                  backgroundColor: AppColors.background,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search_rounded),
                      tooltip: 'Search movies',
                      onPressed: () =>
                          Navigator.of(context).pushNamed(Routes.searchScreen),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsets.fromLTRB(56, 0, 56, 14),
                    title: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.genre.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CinemaDisplayFont.titleLarge.copyWith(
                            fontSize: Dimensions.fontSizeLg,
                          ),
                        ),
                        if (state.totalResults > 0)
                          Text(
                            '${_formatCount(state.totalResults)} titles',
                            style: CinemaMetaFont.badge.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 48.0.h.clamp(44.0, 56.0),
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalInset,
                        vertical: 6,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: MovieSortOption.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final option = MovieSortOption.values[index];
                        final selected = state.sortOption == option;
                        return ChoiceChip(
                          label: Text(option.label),
                          selected: selected,
                          onSelected: (_) {
                            context
                                .read<DiscoverMoviesCubit>()
                                .onChangeSortOption(option);
                          },
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.16),
                          backgroundColor: AppColors.surface,
                          showCheckmark: false,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                          labelStyle: CinemaBodyFont.xsSemiBold.copyWith(
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(Dimensions.radius - 2),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                ..._buildContentSlivers(context, state, horizontalInset),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildContentSlivers(
    BuildContext context,
    DiscoverMoviesState state,
    double horizontalInset,
  ) {
    final columns = Dimensions.movieGridColumns(context);
    final gap = Dimensions.marginSizeBetweenColumn;

    if (state is DiscoverMoviesInit || state is DiscoverMoviesLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            horizontalInset,
            10,
            horizontalInset,
            Dimensions.paddingVerticalSize,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: gap * 1.4,
              crossAxisSpacing: gap,
              childAspectRatio: 0.56,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ShimmerBox(
                      borderRadius: BorderRadius.all(
                        Radius.circular(Dimensions.radius),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const ShimmerBox(height: 13, width: 120),
                  const SizedBox(height: 5),
                  const ShimmerBox(height: 11, width: 48),
                ],
              ),
              childCount: 8,
            ),
          ),
        ),
      ];
    }

    if (state is DiscoverMoviesFailed) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateFeedbackView(
            icon: Icons.wifi_off_rounded,
            accentColor: AppColors.error,
            title: 'Failed to load movies',
            message: state.errorMessage ??
                'Unable to load ${widget.genre.name} movies right now.',
            actionLabel: 'Retry',
            onAction: () =>
                context.read<DiscoverMoviesCubit>().onGetDiscoverMovies(
                      genreId: widget.genre.id,
                      sortOption: state.sortOption,
                    ),
          ),
        ),
      ];
    }

    if (state is DiscoverMoviesEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateFeedbackView(
            icon: Icons.movie_creation_outlined,
            accentColor: AppColors.secondary,
            title: 'No movies found',
            message:
                'There are no titles matching ${widget.genre.name} with the current filter.',
            actionLabel: 'Reload',
            onAction: () =>
                context.read<DiscoverMoviesCubit>().onRefreshMovies(),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(horizontalInset, 10, horizontalInset, 4),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: gap * 1.4,
            crossAxisSpacing: gap,
            childAspectRatio: 0.56,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final movie = state.movies[index];
              final heroTag = 'discover-poster-${widget.genre.id}-${movie.id}';
              return MoviePosterCard(
                movie: movie,
                heroTag: heroTag,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    Routes.movieDetailScreen,
                    arguments: MovieDetailArgs(
                      movieId: movie.id,
                      initialMovie: movie,
                      heroTag: heroTag,
                    ),
                  );
                },
              );
            },
            childCount: state.movies.length,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: PaginationFooter(
          isLoadingMore: state.isLoadingMore,
          hasMore: state.hasMore,
          loadMoreError: state.loadMoreError,
          endLabel: 'All ${widget.genre.name} titles loaded',
          onRetry: () =>
              context.read<DiscoverMoviesCubit>().onLoadMoreMovies(),
        ),
      ),
    ];
  }

  String _formatCount(int count) {
    final s = count.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIndex = s.length - i;
      buf.write(s[i]);
      if (revIndex > 1 && revIndex % 3 == 1) {
        buf.write(',');
      }
    }
    return buf.toString();
  }
}
