import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color.dart';

class Dimensions {
  static double mobileScreenWidth = 575;
  static double tabletScreenWidth = 1100;
  static double contentMaxWidth = 960;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileScreenWidth;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= mobileScreenWidth && width < tabletScreenWidth;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletScreenWidth;

  static bool isLandscapeWide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= mobileScreenWidth && size.width > size.height;
  }

  static int genreGridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 4;
    if (width >= mobileScreenWidth) return 3;
    return 2;
  }

  static int movieGridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= tabletScreenWidth) return 5;
    if (width >= 800) return 4;
    if (width >= 520) return 3;
    return 2;
  }

  static double get paddingSize => 20.0.dm.clamp(16.0, 28.0);
  static double get marginBetweenInputTitleAndBox => 8.0.h.clamp(6.0, 12.0);
  static double get marginBetweenInputBox => 16.0.h.clamp(12.0, 22.0);
  static double get marginSizeHorizontal => 20.0.w.clamp(16.0, 28.0);
  static double get paddingHorizontalSize => 20.0.w.clamp(16.0, 28.0);
  static double get marginSizeVertical => 20.0.h.clamp(14.0, 28.0);
  static double get paddingVerticalSize => 20.0.h.clamp(14.0, 28.0);
  static double get marginSizeBetweenColumn => 12.0.w.clamp(10.0, 20.0);

  static double get buttonHeight => 52.0.h.clamp(46.0, 60.0);
  static double get inputBoxHeight => 52.0.h.clamp(46.0, 60.0);
  static double get appBarHeight => 60.0.h.clamp(54.0, 72.0);

  static double get iconSizeSmall => 12.0.dm.clamp(10.0, 16.0);
  static double get iconSizeDefault => 18.0.dm.clamp(16.0, 22.0);
  static double get iconSizeLarge => 24.0.dm.clamp(20.0, 28.0);
  static double get iconSizeMediumLarge => 40.0.dm.clamp(34.0, 48.0);
  static double get iconSizeExtraLarge => 72.0.dm.clamp(58.0, 88.0);

  static double get fontSizeXs => 12.0.sp.clamp(10.5, 14.0);
  static double get fontSizeSm => 14.0.sp.clamp(12.5, 16.0);
  static double get fontSizeBase => 16.0.sp.clamp(14.0, 18.5);
  static double get fontSizeLg => 18.0.sp.clamp(16.0, 21.0);
  static double get fontSizeXl => 20.0.sp.clamp(17.5, 24.0);
  static double get fontSize2Xl => 24.0.sp.clamp(20.0, 28.0);
  static double get fontSize3Xl => 28.0.sp.clamp(24.0, 34.0);
  static double get fontSize4Xl => 34.0.sp.clamp(28.0, 40.0);
  static double get fontSize5Xl => 40.0.sp.clamp(32.0, 48.0);
  static double get fontSize6Xl => 64.0.sp.clamp(48.0, 80.0);

  static double get radius => 12.0.r.clamp(10.0, 16.0);
  static double get radiusLg => 16.0.r.clamp(12.0, 20.0);
  static double get heightSize => 12.0.h.clamp(8.0, 16.0);
  static double get widthSize => 10.0.w.clamp(8.0, 16.0);
}

class PlusJakartaSans {
  static TextStyle get xsRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeXs,
      );
  static TextStyle get xsMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeXs,
      );
  static TextStyle get xsSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeXs,
      );

  static TextStyle get smRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeSm,
      );
  static TextStyle get smMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeSm,
      );
  static TextStyle get smSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeSm,
      );

  static TextStyle get baseRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeBase,
      );
  static TextStyle get baseMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeBase,
      );
  static TextStyle get baseSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeBase,
      );

  static TextStyle get size2xlRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSize2Xl,
      );
  static TextStyle get size2xlMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSize2Xl,
      );
  static TextStyle get size2xlSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSize2Xl,
      );

  static TextStyle get size3xlRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSize3Xl,
      );
  static TextStyle get size3xlMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSize3Xl,
      );
  static TextStyle get size3xlSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSize3Xl,
      );

  static TextStyle get size4xlRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSize4Xl,
      );
  static TextStyle get size4xlMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSize4Xl,
      );
  static TextStyle get size4xlSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSize4Xl,
      );

  static TextStyle get size5xlRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSize5Xl,
      );
  static TextStyle get size5xlMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSize5Xl,
      );
  static TextStyle get size5xlSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSize5Xl,
      );

  static TextStyle get size6xlRegular => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSize6Xl,
      );
  static TextStyle get size6xlMedium => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSize6Xl,
      );
  static TextStyle get size6xlSemiBold => GoogleFonts.plusJakartaSans(
        color: AppColors.neutral100,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSize6Xl,
      );

  static final PlusJakartaSans _instance = PlusJakartaSans._internal();

  factory PlusJakartaSans() {
    return _instance;
  }

  PlusJakartaSans._internal();
}

class CinemaDisplayFont {
  CinemaDisplayFont._();

  static TextStyle get titleMedium => GoogleFonts.fraunces(
        color: AppColors.textPrimary,
        fontSize: Dimensions.fontSizeBase,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.15,
      );

  static TextStyle get titleLarge => GoogleFonts.fraunces(
        color: AppColors.textPrimary,
        fontSize: Dimensions.fontSizeXl,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.35,
        height: 1.15,
      );

  static TextStyle get headlineMedium => GoogleFonts.fraunces(
        color: AppColors.textPrimary,
        fontSize: Dimensions.fontSize2Xl,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.45,
        height: 1.15,
      );

  static TextStyle get displaySmall => GoogleFonts.fraunces(
        color: AppColors.textPrimary,
        fontSize: Dimensions.fontSize3Xl,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.12,
      );

  static TextStyle get taglineItalic => GoogleFonts.fraunces(
        color: AppColors.textSecondary,
        fontSize: Dimensions.fontSizeSm,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        height: 1.4,
      );

  static TextStyle get brandWordmark => GoogleFonts.fraunces(
        color: AppColors.textPrimary,
        fontSize: Dimensions.fontSize2Xl,
        fontWeight: FontWeight.w700,
        letterSpacing: 4.5,
      );
}

class CinemaBodyFont {
  CinemaBodyFont._();

  static TextStyle get xsRegular => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeXs,
      );
  static TextStyle get xsMedium => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeXs,
      );
  static TextStyle get xsSemiBold => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeXs,
      );

  static TextStyle get smRegular => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeSm,
      );
  static TextStyle get smMedium => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeSm,
      );
  static TextStyle get smSemiBold => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeSm,
      );

  static TextStyle get baseRegular => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w400,
        fontSize: Dimensions.fontSizeBase,
      );
  static TextStyle get baseMedium => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
        fontSize: Dimensions.fontSizeBase,
      );
  static TextStyle get baseSemiBold => GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontSize: Dimensions.fontSizeBase,
      );
}

class CinemaMetaFont {
  CinemaMetaFont._();

  static TextStyle get eyebrow => GoogleFonts.jetBrainsMono(
        color: AppColors.textMuted,
        fontSize: 10.5.sp.clamp(9.5, 12.0),
        fontWeight: FontWeight.w600,
        letterSpacing: 1.5,
      );

  static TextStyle get badge => GoogleFonts.jetBrainsMono(
        color: AppColors.textSecondary,
        fontSize: 11.0.sp.clamp(10.0, 12.5),
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
