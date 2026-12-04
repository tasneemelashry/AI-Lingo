import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/app_outlined_button.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/card_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'comparison_box.dart';

/// كارت 3: One thing to try.
class TryCard extends StatelessWidget {
  const TryCard({
    super.key,
    required this.youWrote,
    required this.soundsBetter,
    required this.explanation,
    required this.saveLabel,
    required this.onSave,
    this.seenTimes = 1,
  });

  final String youWrote;
  final String soundsBetter;
  final String explanation;
  final String saveLabel;
  final VoidCallback onSave;
  final int seenTimes;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            title: 'One thing to try',
            icon: Icons.edit_outlined,
            iconBg: AppColors.vocabNewBg,
            iconColor: AppColors.vocabNewAccent,
            trailing: AppTag(
              label: 'Seen $seenTimes times',
              bg: AppColors.vocabNewBg,
              fg: AppColors.vocabNewText,
            ),
          ),
          SizedBox(height: 12.h),
          ComparisonBox(
            label: 'YOU WROTE',
            text: youWrote,
            bg: AppColors.surfaceCardTint,
            labelColor: AppColors.textSecondary,
            textColor: AppColors.textSecondary,
            strikeThrough: true,
          ),
          SizedBox(height: 8.h),
          ComparisonBox(
            label: 'SOUNDS BETTER',
            text: soundsBetter,
            bg: AppColors.vocabKnownBg,
            labelColor: AppColors.vocabKnownText,
            textColor: AppColors.vocabKnownTextStrong,
          ),
          SizedBox(height: 12.h),
          Text(
            explanation,
            style: AppTextStyles.captionRegular12.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          AppOutlinedButton(
            label: saveLabel,
            icon: Icons.bookmark_border_rounded,
            onPressed: onSave,
          ),
        ],
      ),
    );
  }
}
