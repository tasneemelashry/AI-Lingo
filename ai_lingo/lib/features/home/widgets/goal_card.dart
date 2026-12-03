import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        spacing: 16.w,
        children: [
          SizedBox(
            width: 72.w,
            height: 72.w,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: done / total,
                  strokeWidth: 8.w,
                  backgroundColor: AppColors.brandPrimarySoft,
                  color: AppColors.badgeGold,
                ),
                Center(
                  child: Text(
                    '$done/$total',
                    style: AppTextStyles.levelCode16.copyWith(
                      color: AppColors.neutralWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4.h,
              children: [
                Text(
                  'TODAY’S GOAL',
                  style: AppTextStyles.tagOverline11.copyWith(
                    color: AppColors.textOnPrimaryMuted,
                  ),
                ),
                Text(
                  'Almost there. 4 minutes to go.',
                  style: AppTextStyles.listTermTitle18.copyWith(
                    color: AppColors.neutralWhite,
                  ),
                ),
                Text(
                  'One short chat finishes your day.',
                  style: AppTextStyles.captionRegular12.copyWith(
                    color: AppColors.textOnPrimaryMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
