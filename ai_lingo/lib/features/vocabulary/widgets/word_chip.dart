
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// شيبس صغيرة بتعرض كلمة (coffee / milk / ...).
class WordChip extends StatelessWidget {
  const WordChip({
    super.key,
    required this.label,
    this.bg = AppColors.vocabKnownBg,
    this.fg = AppColors.vocabKnownText,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.filterChipLabel13.copyWith(
          color: fg,
        ),
      ),
    );
  }
}
