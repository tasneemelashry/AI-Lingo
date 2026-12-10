import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GoalCard extends StatelessWidget {
  final int done;
  final int total;

  const GoalCard({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final remaining = total - done;
    final reached = remaining <= 0;
    final fraction = total <= 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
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
                  value: fraction,
                  strokeWidth: 8.w,
                  backgroundColor: AppColors.brandPrimarySoft,
                  color: AppColors.badgeGold,
                ),
                Center(
                  child: Text(
                    '${done > total ? total : done}/$total',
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
                  reached
                      ? 'Goal reached. Nice work!'
                      : done == 0
                      ? '$total minutes to reach your goal.'
                      : 'Almost there. $remaining minutes to go.',
                  style: AppTextStyles.listTermTitle18.copyWith(
                    color: AppColors.neutralWhite,
                  ),
                ),
                Text(
                  reached
                      ? 'Come back tomorrow to keep your streak.'
                      : 'One short chat moves you forward.',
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
