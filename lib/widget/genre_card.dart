import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/model/genre.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class GenreCard extends StatefulWidget {
  final Genre genre;
  final int index;
  final VoidCallback onTap;

  const GenreCard({
    super.key,
    required this.genre,
    required this.index,
    required this.onTap,
  });

  @override
  State<GenreCard> createState() => _GenreCardState();
}

class _GenreCardState extends State<GenreCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final style = _GenreVisualProfile.forGenre(widget.genre);
    final indexLabel = (widget.index + 1).toString().padLeft(2, '0');
    final radius = Dimensions.radiusLg;

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(radius),
          splashColor: style.accent.withValues(alpha: 0.14),
          highlightColor: style.accent.withValues(alpha: 0.06),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: _pressed
                    ? style.accent.withValues(alpha: 0.55)
                    : AppColors.border,
                width: 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  style.accent.withValues(alpha: _pressed ? 0.20 : 0.12),
                  AppColors.surface,
                  AppColors.background,
                ],
                stops: const [0.0, 0.58, 1.0],
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(radius - 1),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    bottom: -14,
                    child: Icon(
                      style.icon,
                      size: 72.0.dm.clamp(60.0, 88.0),
                      color: style.accent.withValues(alpha: 0.08),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background.withValues(
                                  alpha: 0.55,
                                ),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: style.accent.withValues(alpha: 0.32),
                                ),
                              ),
                              child: Text(
                                indexLabel,
                                style: CinemaMetaFont.badge.copyWith(
                                  color: style.accent,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_outward_rounded,
                              size: Dimensions.iconSizeDefault,
                              color: _pressed
                                  ? style.accent
                                  : AppColors.textMuted,
                            ),
                          ],
                        ),
                        Flexible(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.genre.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: CinemaDisplayFont.titleMedium.copyWith(
                                  fontSize: Dimensions.fontSizeBase,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                style.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CinemaBodyFont.xsRegular.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GenreVisualProfile {
  final Color accent;
  final IconData icon;
  final String subtitle;

  const _GenreVisualProfile({
    required this.accent,
    required this.icon,
    required this.subtitle,
  });

  static _GenreVisualProfile forGenre(Genre genre) {
    switch (genre.id) {
      case 28:
        return const _GenreVisualProfile(
          accent: AppColors.secondary,
          icon: Icons.bolt_rounded,
          subtitle: 'High-stakes spectacle',
        );
      case 12:
        return const _GenreVisualProfile(
          accent: AppColors.primary,
          icon: Icons.explore_outlined,
          subtitle: 'Uncharted horizons',
        );
      case 16:
        return const _GenreVisualProfile(
          accent: Color(0xFF38BDF8),
          icon: Icons.auto_awesome_outlined,
          subtitle: 'Handcrafted worlds',
        );
      case 35:
        return const _GenreVisualProfile(
          accent: AppColors.secondary,
          icon: Icons.theater_comedy_outlined,
          subtitle: 'Sharp wit & levity',
        );
      case 80:
        return const _GenreVisualProfile(
          accent: Color(0xFFF87171),
          icon: Icons.gavel_rounded,
          subtitle: 'Noir & underworld',
        );
      case 99:
        return const _GenreVisualProfile(
          accent: Color(0xFF34D399),
          icon: Icons.videocam_outlined,
          subtitle: 'True stories on lens',
        );
      case 18:
        return const _GenreVisualProfile(
          accent: AppColors.primary,
          icon: Icons.movie_filter_outlined,
          subtitle: 'Intimate narratives',
        );
      case 10751:
        return const _GenreVisualProfile(
          accent: AppColors.secondary,
          icon: Icons.wb_sunny_outlined,
          subtitle: 'Shared matinees',
        );
      case 14:
        return const _GenreVisualProfile(
          accent: Color(0xFF60A5FA),
          icon: Icons.auto_fix_high_outlined,
          subtitle: 'Myth & wonder',
        );
      case 36:
        return const _GenreVisualProfile(
          accent: Color(0xFFFBBF24),
          icon: Icons.account_balance_outlined,
          subtitle: 'Chronicles & eras',
        );
      case 27:
        return const _GenreVisualProfile(
          accent: AppColors.error,
          icon: Icons.nights_stay_outlined,
          subtitle: 'Shadows & dread',
        );
      case 10402:
        return const _GenreVisualProfile(
          accent: AppColors.primary,
          icon: Icons.music_note_rounded,
          subtitle: 'Rhythm & score',
        );
      case 9648:
        return const _GenreVisualProfile(
          accent: Color(0xFF93C5FD),
          icon: Icons.search_rounded,
          subtitle: 'Clues & twists',
        );
      case 10749:
        return const _GenreVisualProfile(
          accent: Color(0xFFFB7185),
          icon: Icons.favorite_border_rounded,
          subtitle: 'Heart & longing',
        );
      case 878:
        return const _GenreVisualProfile(
          accent: AppColors.primary,
          icon: Icons.rocket_launch_outlined,
          subtitle: 'Speculative futures',
        );
      case 10770:
        return const _GenreVisualProfile(
          accent: AppColors.textSecondary,
          icon: Icons.live_tv_rounded,
          subtitle: 'Small-screen features',
        );
      case 53:
        return const _GenreVisualProfile(
          accent: AppColors.warning,
          icon: Icons.timer_outlined,
          subtitle: 'Relentless tension',
        );
      case 10752:
        return const _GenreVisualProfile(
          accent: Color(0xFF94A3B8),
          icon: Icons.shield_outlined,
          subtitle: 'Frontline epics',
        );
      case 37:
        return const _GenreVisualProfile(
          accent: AppColors.secondary,
          icon: Icons.landscape_outlined,
          subtitle: 'Dusty frontiers',
        );
      default:
        return const _GenreVisualProfile(
          accent: AppColors.primary,
          icon: Icons.local_movies_outlined,
          subtitle: 'Curated cinema',
        );
    }
  }
}
