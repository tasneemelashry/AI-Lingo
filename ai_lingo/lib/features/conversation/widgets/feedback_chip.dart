import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FeedbackChip extends StatelessWidget {
  const FeedbackChip({super.key, required this.feedback});

  final ReplyFeedback feedback;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: 270.w),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.vocabKnownBg,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '✓  ${feedback.praise}',
              style: AppTextStyles.captionRegular12.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.vocabKnownText,
              ),
            ),
            if (feedback.correctedText != null)
              Text(
                'Try: ${feedback.correctedText}',
                style: AppTextStyles.captionRegular12.copyWith(
                  color: AppColors.vocabKnownTextBody,
                ),
              ),
            if (feedback.tip != null)
              Text(
                feedback.tip!,
                style: AppTextStyles.captionRegular12.copyWith(
                  color: AppColors.vocabKnownTextBody,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
