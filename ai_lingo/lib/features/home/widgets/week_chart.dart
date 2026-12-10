import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WeekChart extends StatelessWidget {
  final List<String> days;
  final List<double> minutes;

  const WeekChart({super.key, required this.days, required this.minutes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        spacing: 16.h,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('This week', style: AppTextStyles.headingSectionTitle17),
              Text(
                '${minutes.where((m) => m > 0).length} of 7 days',
                style: AppTextStyles.labelBold14.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 110.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < days.length; i++)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 6.h,
                    children: [
                      Container(
                        width: 28.w,
                        height: (minutes[i] > 16 ? 16 : minutes[i]) * 6.h + 6.h,
                        decoration: BoxDecoration(
                          color: minutes[i] <= 0
                              ? AppColors.surfaceBrandTint
                              : i == days.length - 1
                              ? AppColors.brandPrimarySoft
                              : AppColors.brandPrimary,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      Text(
                        days[i],
                        style: AppTextStyles.navLabel12.copyWith(
                          color: i == days.length - 1
                              ? AppColors.brandPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
