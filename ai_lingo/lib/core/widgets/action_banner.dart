import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ActionBanner extends StatelessWidget {
  const ActionBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.bg,
    required this.titleColor,
    required this.subtitleColor,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
    this.showArrow = true,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Color bg;
  final Color titleColor;
  final Color subtitleColor;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: ImageIcon(
                    AssetImage(iconAsset),
                    size: 20.sp,
                    color: iconColor,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.labelBold14.copyWith(
                        color: titleColor,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall13
                          .copyWith(color: subtitleColor)
                          .copyWith(fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
              if (showArrow)
                ImageIcon(
                  const AssetImage(AppAssets.arrowRightIcon),
                  size: 18.sp,
                  color: titleColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
