import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'dart:math';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_outlined_button.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/step_progress_bar.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/review/widgets/review_word_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewWordsScreen extends StatefulWidget {
  const ReviewWordsScreen({super.key});

  @override
  State<ReviewWordsScreen> createState() => _ReviewWordsScreenState();
}

class _ReviewWordsScreenState extends State<ReviewWordsScreen> {
  static const int sessionSize = 8;
  static const int quizSize = 5;

  late final List<SavedWord> queue;
  int index = 0;

  @override
  void initState() {
    super.initState();
    queue = context
        .read<LearningCubit>()
        .state
        .reviewQueue
        .take(sessionSize)
        .toList();
  }

  String statusOf(SavedWord word) {
    return word.statusIndex == 1 ? 'Learning' : 'New';
  }

  Future<void> knowIt(SavedWord word) async {
    await context.read<LearningCubit>().markKnown(word.word);
    if (!mounted) return;
    setState(() => index++);
  }

  Future<void> practiceMore() async {
    final words = queue.skip(index).take(quizSize).toList();
    final navigator = Navigator.of(context);
    await navigator.pushNamed(Routes.quiz, arguments: words);
    if (!mounted) return;
    navigator.pop();
  }

  Widget header(BuildContext context) {
    return Row(
      children: [
        CircleIconButton(
          icon: Icons.close_rounded,
          tooltip: 'Close',
          onTap: () => Navigator.pop(context),
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: StepProgressBar(
            current: queue.isEmpty ? 0 : min(index + 1, queue.length),
            total: queue.isEmpty ? 1 : queue.length,
          ),
        ),
      ],
    );
  }

  Widget emptyState(BuildContext context, String title, String message) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(context),
        const Spacer(),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.headingScreenTitle26,
        ),
        SizedBox(height: 8.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyDefault15.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        AppPrimaryButton(
          label: 'Close',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final finished = queue.isNotEmpty && index >= queue.length;
    final word = queue.isNotEmpty && !finished ? queue[index] : null;
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            8.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: queue.isEmpty
              ? emptyState(
                  context,
                  'Nothing to review yet',
                  'Save words during a chat and they will show up here.',
                )
              : finished
              ? emptyState(
                  context,
                  'All done for now',
                  'Nice work. Your words are getting stronger.',
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(context),
                    SizedBox(height: 20.h),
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
                              word: word!.word,
                              meaning: word.definition,
                              example: word.example,
                              status: statusOf(word),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: AppOutlinedButton(
                            label: 'Practice more',
                            height: 50,
                            bg: AppColors.neutralWhite,
                            borderColor: AppColors.borderStrong,
                            textColor: AppColors.textPrimary,
                            onPressed: practiceMore,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: AppPrimaryButton(
                            label: 'I know it',
                            onPressed: () => knowIt(word),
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
