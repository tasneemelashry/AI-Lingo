import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_outlined_button.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/step_progress_bar.dart';
import 'package:ai_lingo/features/review/widgets/review_word_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewWordsScreen extends StatelessWidget {
  const ReviewWordsScreen({
    super.key,
    /*
    required this.onClose,
    required this.onPracticeMore,
    required this.onKnowIt,
    */
    this.current = 3,
    this.total = 8,
    this.word = 'reservation',
    this.meaning = 'A booking for a room or a table.',
    this.example = 'I have a reservation for two at seven.',
    this.status = 'Learning',
  });

  /*
  final VoidCallback onClose;
  final VoidCallback onPracticeMore;
  final VoidCallback onKnowIt;
  */

  final int current;
  final int total;
  final String word;
  final String meaning;
  final String example;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Header ----------
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Close',
                    onTap: () {
                      // Connect close action here.
                    },
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: StepProgressBar(current: current, total: total),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // ---------- Title + Word Card ----------
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'REVIEW',
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        'Do you remember this word?',
                        style: AppTextStyles.headingScreenTitle26,
                      ),
                      SizedBox(height: 16.h),
                      ReviewWordCard(
                        word: word,
                        meaning: meaning,
                        example: example,
                        status: status,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // ---------- Buttons ----------
              Row(
                children: [
                  Expanded(
                    child: AppOutlinedButton(
                      label: 'Practice more',
                      height: 50,
                      bg: AppColors.neutralWhite,
                      borderColor: AppColors.borderStrong,
                      textColor: AppColors.textPrimary,
                      onPressed: () {
                        // Connect practice action here.
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: AppPrimaryButton(
                      label: 'I know it',
                      onPressed: () {
                        // Connect know-it action here.
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
