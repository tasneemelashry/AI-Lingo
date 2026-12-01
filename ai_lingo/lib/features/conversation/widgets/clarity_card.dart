import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/score_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// الكارت البنفسجي: الحلقة + CLARITY + العنوان + الوصف.
class ClarityCard extends StatelessWidget {
  const ClarityCard({
    super.key,
    required this.score,
    required this.total,
    required this.title,
    required this.description,
  });

  final int score;
  final int total;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160.h,
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Center(
        child: Row(
          children: [
            ScoreRing(score: score, total: total),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CLARITY',
                    style: AppTextStyles.tagOverline11.copyWith(
                      color: AppColors.textOnPrimaryMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    title,
                    style: AppTextStyles.headingSectionTitle17.copyWith(
                      color: AppColors.neutralWhite,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textOnPrimaryMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
