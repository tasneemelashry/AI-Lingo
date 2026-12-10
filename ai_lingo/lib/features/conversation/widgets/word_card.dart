import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.expression,
    required this.onSave,
    required this.onDismiss,
    required this.onSpeak,
  });

  final NewExpression expression;
  final void Function() onSave;
  final void Function() onDismiss;
  final void Function() onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 38.w),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.vocabNewAccent, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10.h,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.w,
            children: [
              // The word, speaker and part of speech wrap onto new lines when
              // the word is long, so the NEW WORD tag always stays inside.
              Expanded(
                child: Wrap(
                  spacing: 8.w,
                  runSpacing: 2.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(expression.word, style: AppTextStyles.listTermTitle18),
                    InkWell(
                      onTap: onSpeak,
                      borderRadius: BorderRadius.circular(20.r),
                      child: Padding(
                        padding: EdgeInsets.all(4.r),
                        child: const Icon(
                          Icons.volume_up_outlined,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                    Text(
                      expression.partOfSpeech,
                      style: AppTextStyles.bodySmall13.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.vocabNewBg,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  'NEW WORD',
                  style: AppTextStyles.tagOverline11.copyWith(
                    color: AppColors.vocabNewText,
                  ),
                ),
              ),
            ],
          ),
          Text(expression.definition, style: AppTextStyles.bodyHint14),
          Row(
            spacing: 10.w,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_border),
                  label: Text(
                    'Save expression',
                    style: AppTextStyles.labelBold14.copyWith(
                      color: AppColors.neutralWhite,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPrimary,
                    foregroundColor: AppColors.neutralWhite,
                    fixedSize: Size.fromHeight(44.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: onDismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceCardTint,
                  fixedSize: Size(84.w, 44.h),
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'Got it',
                  maxLines: 1,
                  softWrap: false,
                  style: AppTextStyles.labelBold14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
