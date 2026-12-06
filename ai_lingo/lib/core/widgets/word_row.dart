import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// صف كلمة: الكلمة + معناها + widget على اليمين (تاج أو زرار).
/// هيتستخدم كمان في شاشة Vocabulary.
class WordRow extends StatelessWidget {
  const WordRow({
    super.key,
    required this.word,
    required this.meaning,
    this.trailing,
  });

  final String word;
  final String meaning;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(word, style: AppTextStyles.labelStrong15),
              SizedBox(height: 2.h),
              Text(
                meaning,
                style: AppTextStyles.captionRegular12.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
