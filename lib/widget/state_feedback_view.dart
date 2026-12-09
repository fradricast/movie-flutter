import 'package:flutter/material.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';

class StateFeedbackView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? accentColor;
  final bool compact;

  const StateFeedbackView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.accentColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = accentColor ?? AppColors.primary;
    final badgeSize = compact
        ? Dimensions.iconSizeMediumLarge + 4
        : Dimensions.iconSizeMediumLarge + 12;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact
              ? Dimensions.paddingHorizontalSize * 0.9
              : Dimensions.paddingHorizontalSize * 1.2,
          vertical: compact
              ? Dimensions.paddingVerticalSize
              : Dimensions.paddingVerticalSize * 1.5,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: EdgeInsets.all(
            compact ? Dimensions.paddingSize * 0.9 : Dimensions.paddingSize * 1.1,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(Dimensions.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tone.withValues(alpha: 0.12),
                  border: Border.all(color: tone.withValues(alpha: 0.32)),
                ),
                child: Icon(
                  icon,
                  color: tone,
                  size: compact
                      ? Dimensions.iconSizeLarge - 2
                      : Dimensions.iconSizeLarge + 2,
                ),
              ),
              SizedBox(height: Dimensions.heightSize),
              Text(
                title,
                textAlign: TextAlign.center,
                style: CinemaDisplayFont.titleMedium.copyWith(
                  fontSize: compact ? Dimensions.fontSizeBase : Dimensions.fontSizeLg,
                ),
              ),
              SizedBox(height: Dimensions.marginBetweenInputTitleAndBox * 0.75),
              Text(
                message,
                textAlign: TextAlign.center,
                style: CinemaBodyFont.smRegular.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: Dimensions.marginBetweenInputBox),
                FilledButton.icon(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    minimumSize: Size(0, Dimensions.buttonHeight * 0.85),
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingHorizontalSize,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                    ),
                  ),
                  icon: Icon(Icons.refresh_rounded, size: Dimensions.iconSizeDefault),
                  label: Text(
                    actionLabel!,
                    style: CinemaBodyFont.smSemiBold.copyWith(
                      color: AppColors.background,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
