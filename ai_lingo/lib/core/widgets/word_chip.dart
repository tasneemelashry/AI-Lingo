import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WordChip extends StatelessWidget {
  const WordChip({super.key, required this.word, this.isNew = false});

  final String word;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isNew ? AppColors.vocabNewBg : AppColors.vocabKnownBg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        isNew ? '$word · new' : word,
        style: AppTextStyles.labelBold14.copyWith(
          fontSize: 13.sp,
          color: isNew ? AppColors.vocabNewText : AppColors.vocabKnownText,
        ),
      ),
    );
  }
}
