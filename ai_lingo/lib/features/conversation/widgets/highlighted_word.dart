import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HighlightedWord extends StatelessWidget {
  const HighlightedWord({
    super.key,
    required this.word,
    required this.onTap,
    this.isNew = false,
  });

  final String word;
  final bool isNew;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        decoration: BoxDecoration(
          color: isNew ? AppColors.vocabNewBg : AppColors.vocabKnownBg,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isNew
                ? AppColors.vocabNewAccent
                : AppColors.vocabKnownAccent,
          ),
        ),
        child: Text(
          word,
          style: AppTextStyles.labelBold14.copyWith(
            fontSize: 15.sp,
            color: isNew
                ? AppColors.vocabNewTextStrong
                : AppColors.vocabKnownTextStrong,
          ),
        ),
      ),
    );
  }
}
