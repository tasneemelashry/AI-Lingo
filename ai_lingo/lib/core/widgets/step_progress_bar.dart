import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// شريط تقدّم + عداد "current/total" (مثلاً 3/8).
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    super.key,
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: current / total),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                minHeight: 6.h,
                backgroundColor: AppColors.surfaceBrandTint,
                valueColor: const AlwaysStoppedAnimation(
                  AppColors.brandPrimary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          '$current/$total',
          style: AppTextStyles.captionRegular12.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
