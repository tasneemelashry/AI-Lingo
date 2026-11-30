import 'package:ai_lingo/corْءe/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/features/conversation/widgets/clarity_card.dart';
import 'package:ai_lingo/features/conversation/widgets/new_words_card.dart';
import 'package:ai_lingo/features/conversation/widgets/try_card.dart';
import 'package:ai_lingo/features/conversation/widgets/went_well_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({
    super.key,
   /* required this.onBack,
    required this.onPracticeAgain,
    required this.onBackHome,*/
  });

  /*final VoidCallback onBack;
  final VoidCallback onPracticeAgain;
  final VoidCallback onBackHome;*/

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- الهيدر ----------
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    iconSize: 14,
                    tooltip: 'Back',
                    onTap: (){},
                  ),
                  SizedBox(width: 10.w),
                  Text(' Your feedback',
                      style: AppTextStyles().headingSectionTitle17),
                ],
              ),
              SizedBox(height: 14.h),

              // ---------- كارت 1 ----------
              const ClarityCard(
                score: 5,
                total: 9,
                title: ' Clear and polite.\n Great job!',
                description: ' Your café chat was easy to\n follow.',
              ),
              SizedBox(height: 12.h),

              // ---------- كارت 2 ----------
              const WentWellCard(items: [
                'You answered every question with a full sentence.',
                'You reused “recommend” and “available” correctly.',
                'You said “please” and “thank you” naturally.',
              ]),
              SizedBox(height: 12.h),

              // ---------- كارت 3 ----------
              TryCard(
                seenTimes: 3,
                youWrote: 'I want a coffee.',
                soundsBetter: 'I’d like a coffee, please.',
                explanation:
                    '“I’d like” is softer than “I want” when you order. People use it every day.',
                saveLabel: 'Save “I’d like...”',
                onSave: () {},
              ),
              SizedBox(height: 12.h),

              // ---------- كارت 4 ----------
              NewWordsCard(
                words: const [
                  NewWord(
                    word: 'latte',
                    meaning: 'A coffee made with hot milk',
                    saved: true,
                  ),
                  NewWord(
                    word: 'decaf',
                    meaning: 'Coffee without much caffeine',
                  ),
                ],
                onChanged: (_) {},
              ),

              SizedBox(height: 16.h),
              AppPrimaryButton(
                label: 'Practice again',
                onPressed:  (){},
              ),
              SizedBox(height: 4.h),
              AppTextButton(label: 'Back to home', onPressed:  (){}),
            ],
          ),
        ),
      ),
    );
  }
}