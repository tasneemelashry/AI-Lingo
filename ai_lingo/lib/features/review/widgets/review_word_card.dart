import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/example_sentence.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


/// كارت الكلمة: تاج الحالة + الكلمة + فاصل + المعنى + مثال.
class ReviewWordCard extends StatelessWidget {
  const ReviewWordCard({
    super.key,
    required this.word,
    required this.meaning,
    required this.example,
    this.status = 'Learning',
  });

  final String word;
  final String meaning;
  final String example;
  final String status;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTag(
            label: status,
            bg: AppColors.surfaceBrandTint,
            fg: AppColors.brandPrimaryDark,
          ),
          SizedBox(height: 14.h),
          Text(word, style: AppTextStyles.reviewWord36),
          SizedBox(height: 14.h),
          const Divider(height: 1, color: AppColors.borderDefault),
          SizedBox(height: 14.h),
          Text(
            meaning,
            style: AppTextStyles.bodyDefault15.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.surfaceCardTint,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: ExampleSentence(sentence: example, highlight: word),
          ),
        ],
      ),
    );
  }
}
