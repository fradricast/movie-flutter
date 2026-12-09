import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/routes.dart';
import 'package:movies_test/model/genre.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/widget.dart';

enum _GenreShelfCategory {
  all('All', '', {}),
  adrenaline(
    'Adrenaline',
    'Action, Adventure, Crime, Thriller & War',
    {28, 12, 80, 53, 10752},
  ),
  story(
    'Story & Mind',
    'Drama, Comedy, Romance, Mystery & Docs',
    {18, 35, 10749, 9648, 99},
  ),
  worlds(
    'Worlds',
    'Sci-Fi, Fantasy, Animation, Horror & Family',
    {878, 14, 16, 27, 10751},
  ),
  archive(
    'Archive',
    'History, Music, Western & Specials',
    {36, 10402, 37, 10770},
  );

  final String label;
  final String description;
  final Set<int> genreIds;

  const _GenreShelfCategory(this.label, this.description, this.genreIds);

  static _GenreShelfCategory forGenre(Genre genre) {
    for (final cat in _GenreShelfCategory.values) {
      if (cat != _GenreShelfCategory.all && cat.genreIds.contains(genre.id)) {
        return cat;
      }
    }
    return _GenreShelfCategory.archive;
  }
}

class _GenreShelf {
  final _GenreShelfCategory category;
  final List<Genre> genres;

  const _GenreShelf({required this.category, required this.genres});
}

class GenresScreen extends StatefulWidget {
  const GenresScreen({super.key});

  @override
  State<GenresScreen> createState() => _GenresScreenState();
}

class _GenresScreenState extends State<GenresScreen> {
  _GenreShelfCategory _selectedCategory = _GenreShelfCategory.all;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<GenresCubit>();
    if (cubit.state is GenresInit) {
      cubit.onGetGenres();
    }
  }

  void _openGenre(Genre genre) {
    Navigator.of(context).pushNamed(
      Routes.discoverMoviesScreen,
      arguments: genre,
    );
  }

  double _centeredHorizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width > Dimensions.contentMaxWidth) {
      return (width - Dimensions.contentMaxWidth) / 2 +
          Dimensions.paddingHorizontalSize;
    }
    return Dimensions.paddingHorizontalSize;
  }

  List<_GenreShelf> _buildShelves(List<Genre> genres) {
    final grouped = <_GenreShelfCategory, List<Genre>>{
      _GenreShelfCategory.adrenaline: [],
      _GenreShelfCategory.story: [],
      _GenreShelfCategory.worlds: [],
      _GenreShelfCategory.archive: [],
    };
    for (final genre in genres) {
      grouped[_GenreShelfCategory.forGenre(genre)]!.add(genre);
    }

    return grouped.entries
        .where((entry) => entry.value.isNotEmpty)
        .map((entry) => _GenreShelf(category: entry.key, genres: entry.value))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final horizontalInset = _centeredHorizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<GenresCubit, GenresState>(
          builder: (context, state) {
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () => context.read<GenresCubit>().onRefreshGenres(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  _buildHeader(context, state, horizontalInset),
                  if (state is GenresSuccess)
                    _buildCategoryFilterBar(
                      context,
                      state.genres,
                      horizontalInset,
                    ),
                  ..._buildBodySlivers(context, state, horizontalInset),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    GenresState state,
    double horizontalInset,
  ) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalInset,
          Dimensions.paddingVerticalSize * 0.85,
          horizontalInset,
          Dimensions.paddingVerticalSize * 0.55,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'TMDB OFFICIAL ARCHIVE',
                        style: CinemaMetaFont.eyebrow.copyWith(
                          color: AppColors.secondary,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Dimensions.marginBetweenInputTitleAndBox),
                  Text(
                    'Explore by Genre',
                    style: CinemaDisplayFont.displaySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state is GenresSuccess
                        ? '${state.genres.length} official categories · Swipe shelves to explore'
                        : 'Curated film categories ready to explore',
                    style: CinemaBodyFont.smRegular.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: Dimensions.widthSize),
            IconButton(
              onPressed: () {
                Navigator.of(context).pushNamed(Routes.searchScreen);
              },
              tooltip: 'Search movies',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                padding: EdgeInsets.all(Dimensions.paddingSize * 0.58),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                ),
              ),
              icon: Icon(
                Icons.search_rounded,
                size: Dimensions.iconSizeLarge - 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilterBar(
    BuildContext context,
    List<Genre> genres,
    double horizontalInset,
  ) {
    final shelves = _buildShelves(genres);
    final available = [
      _GenreShelfCategory.all,
      ...shelves.map((s) => s.category),
    ];

    return SliverToBoxAdapter(
      child: Column(
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalInset,
                vertical: 5,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: available.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = available[index];
                final selected = _selectedCategory == category;
                return ChoiceChip(
                  label: Text(category.label),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedCategory = category);
                  },
                  selectedColor: AppColors.primary.withValues(alpha: 0.14),
                  backgroundColor: AppColors.surface,
                  showCheckmark: false,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: CinemaBodyFont.xsSemiBold.copyWith(
                    color:
                        selected ? AppColors.primary : AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              10,
              horizontalInset,
              4,
            ),
            child: const Divider(height: 1),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    GenresState state,
    double horizontalInset,
  ) {
    final cardHeight = 136.0.h.clamp(132.0, 152.0);
    final cardWidth = 172.0.w.clamp(158.0, 204.0);
    final gap = Dimensions.marginSizeBetweenColumn;

    if (state is GenresInit || state is GenresLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.only(
            top: 12,
            bottom: Dimensions.paddingVerticalSize * 1.3,
          ),
          sliver: SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, _) =>
                SizedBox(height: Dimensions.marginSizeVertical),
            itemBuilder: (_, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                  child: const ShimmerBox(width: 140, height: 18),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: cardHeight,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 4,
                    separatorBuilder: (_, _) => SizedBox(width: gap),
                    itemBuilder: (_, _) => SizedBox(
                      width: cardWidth,
                      child: ShimmerBox(
                        borderRadius: BorderRadius.all(
                          Radius.circular(Dimensions.radiusLg),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    if (state is GenresFailed) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateFeedbackView(
            icon: Icons.cloud_off_rounded,
            accentColor: AppColors.error,
            title: 'Unable to load genres',
            message: state.errorMessage ??
                'Could not fetch movie genres. Check your connection and try again.',
            actionLabel: 'Retry',
            onAction: () => context.read<GenresCubit>().onGetGenres(),
          ),
        ),
      ];
    }

    if (state is GenresEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: StateFeedbackView(
            icon: Icons.category_outlined,
            accentColor: AppColors.secondary,
            title: 'No genres available',
            message: 'No official movie genres were returned by TMDB.',
            actionLabel: 'Refresh',
            onAction: () => context.read<GenresCubit>().onGetGenres(),
          ),
        ),
      ];
    }

    final genres = state.genres;
    final shelves = _buildShelves(genres);

    if (_selectedCategory == _GenreShelfCategory.all) {
      return [
        SliverPadding(
          padding: EdgeInsets.only(
            top: 14,
            bottom: Dimensions.paddingVerticalSize * 1.4,
          ),
          sliver: SliverList.separated(
            itemCount: shelves.length,
            separatorBuilder: (_, _) =>
                SizedBox(height: Dimensions.marginSizeVertical),
            itemBuilder: (context, shelfIndex) {
              final shelf = shelves[shelfIndex];
              final shelfNum = (shelfIndex + 1).toString().padLeft(2, '0');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalInset),
                    child: Row(
                      children: [
                        Text(
                          shelfNum,
                          style: CinemaMetaFont.badge.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            shelf.category.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CinemaDisplayFont.titleMedium.copyWith(
                              fontSize: Dimensions.fontSizeLg,
                            ),
                          ),
                        ),
                        if (shelf.genres.length > 2 &&
                            Dimensions.isMobile(context)) ...[
                          Text(
                            'Swipe →',
                            style: CinemaMetaFont.badge.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '${shelf.genres.length}',
                            style: CinemaMetaFont.badge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: cardHeight,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalInset,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: shelf.genres.length,
                      separatorBuilder: (_, _) => SizedBox(width: gap),
                      itemBuilder: (context, itemIndex) {
                        final genre = shelf.genres[itemIndex];
                        final globalIndex = genres.indexOf(genre);
                        return SizedBox(
                          width: cardWidth,
                          child: GenreCard(
                            genre: genre,
                            index: globalIndex >= 0 ? globalIndex : itemIndex,
                            onTap: () => _openGenre(genre),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ];
    }

    final filtered = genres
        .where((g) => _GenreShelfCategory.forGenre(g) == _selectedCategory)
        .toList(growable: false);
    final displayGenres = filtered.isNotEmpty ? filtered : genres;

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          horizontalInset,
          14,
          horizontalInset,
          10,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            _selectedCategory.description,
            style: CinemaBodyFont.xsRegular.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          horizontalInset,
          0,
          horizontalInset,
          Dimensions.paddingVerticalSize * 1.4,
        ),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: Dimensions.genreGridColumns(context),
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: cardHeight,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final genre = displayGenres[index];
              final globalIndex = genres.indexOf(genre);
              return GenreCard(
                genre: genre,
                index: globalIndex >= 0 ? globalIndex : index,
                onTap: () => _openGenre(genre),
              );
            },
            childCount: displayGenres.length,
          ),
        ),
      ),
    ];
  }
}
