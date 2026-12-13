import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  const OptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18.r),
      side: BorderSide(
        color: selected ? AppColors.brandPrimary : AppColors.borderDefault,
        width: selected ? 1.6 : 1,
      ),
    );
    return Material(
      color: selected ? AppColors.surfaceBrandTint : AppColors.neutralWhite,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: EdgeInsets.all(14.r),
          child: Row(
            children: [
              if (leading != null) ...[leading!, SizedBox(width: 14.w)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTextStyles.labelStrong15),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.brandPrimary,
                  size: 22.sp,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class LevelBadge extends StatelessWidget {
  final String code;
  final double size;

  const LevelBadge({super.key, required this.code, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceBrandTint,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Text(
        code,
        style: AppTextStyles.levelCode16.copyWith(
          color: AppColors.brandPrimary,
        ),
      ),
    );
  }
}

class ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const ToggleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.neutralWhite
        : AppColors.textPrimary;
    return Material(
      color: selected ? AppColors.brandPrimary : AppColors.neutralWhite,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.brandPrimary : AppColors.borderDefault,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
          child: Text(
            label,
            style: AppTextStyles.labelBold14.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
