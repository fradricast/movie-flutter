import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:movies_test/bloc/bloc.dart';
import 'package:movies_test/config/routes.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final configFuture =
        context.read<TmdbConfigCubit>().onLoadConfiguration();
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 850));

    await Future.wait([
      minDelay,
      configFuture.timeout(
        const Duration(milliseconds: 1800),
        onTimeout: () {},
      ),
    ]);

    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacementNamed(Routes.homeScreen);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: Dimensions.iconSizeExtraLarge,
                  height: Dimensions.iconSizeExtraLarge,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(Dimensions.radiusLg),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Icon(
                    Icons.local_movies_rounded,
                    color: AppColors.primary,
                    size: Dimensions.iconSizeMediumLarge - 4,
                  ),
                ),
                SizedBox(height: Dimensions.marginSizeVertical),
                Text(
                  'CINEFOLIO',
                  style: CinemaDisplayFont.brandWordmark,
                ),
                const SizedBox(height: 6),
                Text(
                  'CURATED FILM CATALOG',
                  style: CinemaMetaFont.eyebrow.copyWith(
                    letterSpacing: 2.2,
                  ),
                ),
                SizedBox(height: Dimensions.marginSizeVertical * 1.2),
                SizedBox(
                  width: 96.0.w.clamp(80.0, 130.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: const LinearProgressIndicator(
                      minHeight: 2.5,
                      backgroundColor: AppColors.surfaceVariant,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
