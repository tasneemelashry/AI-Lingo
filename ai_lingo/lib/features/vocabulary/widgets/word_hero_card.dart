import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت الكلمة البرتقالي فوق: تاج + نوع الكلمة + الكلمة + المعنى.
class WordHeroCard extends StatelessWidget {
  const WordHeroCard({
    super.key,
    required this.word,
    required this.partOfSpeech,
    required this.meaning,
    this.tagLabel = 'New word',
  });

  final String word;
  final String partOfSpeech;
  final String meaning;
  final String tagLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        width: double.infinity,
        color: AppColors.vocabNewBg, // من غير padding هنا
        child: Stack(
          children: [
            // دايرة الديكور (بتلزق في الركن اليمين فوق زي الفيجما)
            Positioned(
              top: -30.h,
              right: -40.w,
              child: Container(
                width: 150.r,
                height: 150.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.vocabNewAccent.withValues(alpha: 0.3),
                ),
              ),
            ),

            // المحتوى وعليه البادنج
            Padding(
              padding: EdgeInsets.all(18.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppTag(
                        label: tagLabel,
                        bg: AppColors.neutralWhite,
                        fg: AppColors.vocabNewText,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        partOfSpeech,
                        style: AppTextStyles.captionRegular12.copyWith(
                          color: AppColors.vocabNewText,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    word,
                    style: AppTextStyles.wordDetailTerm40.copyWith(
                      color: AppColors.vocabNewTextStrong,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    meaning,
                    style: AppTextStyles.bodyHint14.copyWith(
                      color: AppColors.vocabNewTextStrong,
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