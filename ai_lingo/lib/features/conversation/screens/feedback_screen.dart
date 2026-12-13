import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/features/conversation/models/chat_summary.dart';
import 'package:ai_lingo/features/conversation/widgets/clarity_card.dart';
import 'package:ai_lingo/features/conversation/widgets/new_words_card.dart';
import 'package:ai_lingo/features/conversation/widgets/try_card.dart';
import 'package:ai_lingo/features/conversation/widgets/went_well_card.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FeedbackScreen extends StatelessWidget {
  final ChatSummary? summary;

  const FeedbackScreen({super.key, this.summary});

  String clarityTitle(int clear, int total) {
    if (total == 0) return 'Nice start!';
    final ratio = clear / total;
    if (ratio >= 0.8) return 'Clear and natural.\nGreat job!';
    if (ratio >= 0.5) return 'Mostly clear.\nKeep going!';
    return 'Good effort.\nLet’s polish it.';
  }

  @override
  Widget build(BuildContext context) {
    final data = summary;
    final learning = context.read<LearningCubit>();
    final corrections = data?.corrections ?? [];
    final praises = data?.praises ?? [];
    final expressions = data?.expressions ?? [];
    final firstFix = corrections.isEmpty ? null : corrections.first;
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  8.h,
                  AppSpacing.screenH,
                  16.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          iconSize: 14,
                          tooltip: 'Back',
                          onTap: () => Navigator.pop(context),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          'Your feedback',
                          style: AppTextStyles.headingSectionTitle17,
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    if (data == null)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: Text(
                          'Finish a chat to see your feedback here.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyDefault15.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else ...[
                      ClarityCard(
                        score: data.clearReplies,
                        total: data.replies == 0 ? 1 : data.replies,
                        title: clarityTitle(data.clearReplies, data.replies),
                        description:
                            'Your ${data.record.scenarioTitle.toLowerCase()} chat\nwas easy to follow.',
                      ),
                      SizedBox(height: 12.h),
                      if (praises.isNotEmpty) ...[
                        WentWellCard(items: praises),
                        SizedBox(height: 12.h),
                      ],
                      if (firstFix != null) ...[
                        TryCard(
                          seenTimes: corrections.length,
                          youWrote: firstFix.userText,
                          soundsBetter: firstFix.feedback.correctedText!,
                          explanation: firstFix.feedback.tip ?? '',
                          saveLabel: 'Save this phrase',
                          onSave: () => learning.savePhrase(
                            firstFix.feedback.correctedText!,
                            firstFix.feedback.tip ?? 'A natural way to say it.',
                            data.record.scenarioTitle,
                          ),
                        ),
                        SizedBox(height: 12.h),
                      ],
                      if (expressions.isNotEmpty)
                        NewWordsCard(
                          words: [
                            for (final expression in expressions)
                              NewWord(
                                word: expression.word,
                                meaning: expression.definition,
                                saved: learning.isSaved(expression.word),
                              ),
                          ],
                          onChanged: (word) {
                            if (word.saved) {
                              final expression = expressions.firstWhere(
                                (e) => e.word == word.word,
                              );
                              learning.saveWord(
                                expression,
                                data.record.scenarioTitle,
                              );
                            } else {
                              learning.removeWord(word.word);
                            }
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                0,
                AppSpacing.screenH,
                16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 16.h),
                  AppPrimaryButton(
                    label: 'Practice again',
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.practice,
                      (route) => false,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  AppTextButton(
                    label: 'Back to home',
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.home,
                      (route) => false,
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
