import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/routes.dart';
import 'package:movies_test/screen/movie_detail_screen.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<SearchMoviesCubit>().onClearSearch();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      context.read<SearchMoviesCubit>().onLoadMoreSearch();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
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
    final columns = Dimensions.movieGridColumns(context);
    final gap = Dimensions.marginSizeBetweenColumn;
    final horizontalInset = _centeredHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        titleSpacing: 0,
        title: Padding(
          padding: EdgeInsets.only(right: Dimensions.paddingHorizontalSize * 0.85),
          child: SizedBox(
            height: Dimensions.inputBoxHeight * 0.86,
            child: TextField(
              controller: _textController,
              autofocus: true,
              textInputAction: TextInputAction.search,
              style: CinemaBodyFont.baseRegular.copyWith(
                color: AppColors.textPrimary,
                fontSize: Dimensions.fontSizeSm + 1,
              ),
              onChanged: (value) {
                setState(() {});
                context.read<SearchMoviesCubit>().onQueryChanged(value);
              },
              decoration: InputDecoration(
                hintText: 'Search film titles...',
                hintStyle: CinemaBodyFont.smRegular.copyWith(
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.surface,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.textMuted,
                  size: Dimensions.iconSizeDefault + 2,
                ),
                suffixIcon: _textController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: Dimensions.iconSizeDefault + 1,
                        ),
                        onPressed: () {
                          _textController.clear();
                          setState(() {});
                          context.read<SearchMoviesCubit>().onClearSearch();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<SearchMoviesCubit, SearchMoviesState>(
        builder: (context, state) {
          if (state is SearchMoviesInit) {
            return const StateFeedbackView(
              icon: Icons.movie_outlined,
              accentColor: AppColors.primary,
              title: 'Search TMDB catalog',
              message:
                  'Type a movie title to find details, trailers, and reviews.',
            );
          }

          if (state is SearchMoviesLoading) {
            return GridView.builder(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalInset,
                vertical: Dimensions.paddingVerticalSize * 0.8,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: gap * 1.4,
                crossAxisSpacing: gap,
                childAspectRatio: 0.56,
              ),
              itemCount: 8,
              itemBuilder: (_, _) => Column(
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
                  const ShimmerBox(height: 13, width: 110),
                ],
              ),
            );
          }

          if (state is SearchMoviesFailed) {
            return StateFeedbackView(
              icon: Icons.error_outline_rounded,
              accentColor: AppColors.error,
              title: 'Search failed',
              message:
                  state.errorMessage ?? 'Unable to search movies right now.',
              actionLabel: 'Retry',
              onAction: () =>
                  context.read<SearchMoviesCubit>().onRetrySearch(),
            );
          }

          if (state is SearchMoviesEmpty) {
            return StateFeedbackView(
              icon: Icons.search_off_rounded,
              accentColor: AppColors.secondary,
              title: 'No matching films',
              message:
                  'No movies matched "${state.query}". Try a different keyword.',
            );
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalInset,
                  12,
                  horizontalInset,
                  4,
                ),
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
                      final heroTag = 'search-poster-${movie.id}';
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
                  endLabel: 'End of search results',
                  onRetry: () =>
                      context.read<SearchMoviesCubit>().onLoadMoreSearch(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
