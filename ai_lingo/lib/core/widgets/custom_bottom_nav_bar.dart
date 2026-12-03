import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final void Function(int index) onTap;

  static const List<String> labels = [
    'Home',
    'Practice',
    'Words',
    'Progress',
    'Profile',
  ];

  static const List<String> icons = [
    AppAssets.homeIcon,
    AppAssets.practiceIcon,
    AppAssets.bookIcon,
    AppAssets.progressIcon,
    AppAssets.profileIcon,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: const BoxDecoration(
        color: AppColors.neutralWhite,
        border: Border(top: BorderSide(color: AppColors.borderDefault)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < labels.length; i++)
              InkWell(
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(16.r),
                child: SizedBox(
                  width: 68.w,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4.h,
                    children: [
                      Container(
                        width: 56.w,
                        height: 30.h,
                        decoration: BoxDecoration(
                          color: i == currentIndex
                              ? AppColors.surfaceBrandTint
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        child: Center(
                          child: Image.asset(
                            icons[i],
                            width: 22.w,
                            color: i == currentIndex
                                ? AppColors.brandPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        labels[i],
                        style: AppTextStyles.navLabel12.copyWith(
                          color: i == currentIndex
                              ? AppColors.brandPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
