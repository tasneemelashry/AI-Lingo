import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:ai_lingo/features/quiz/widgets/question_card.dart';
import 'package:ai_lingo/features/setup/screens/level_check_screen.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final String? grammarTopicId;

  const QuizScreen({
    super.key,
    this.title = 'Review your words',
    this.grammarTopicId,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool saved = false;

  void saveResults(QuizDone done) {
    if (saved) return;
    saved = true;
    final learning = context.read<LearningCubit>();
    final topicId = widget.grammarTopicId;
    if (topicId != null) {
      final percent = done.answers.isEmpty
          ? 0
          : (done.correct * 100 / done.answers.length).round();
      learning.recordGrammar(topicId, percent);
      return;
    }
    for (final answer in done.answers) {
      learning.reviewResult(answer.question.word, answer.isCorrect);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocConsumer<QuizCubit, QuizState>(
      listener: (context, state) {
        if (state is QuizDone) saveResults(state);
      },
      builder: (context, state) {
        if (state is QuizError) {
          return Scaffold(
            backgroundColor: AppColors.surfaceBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ErrorView(
                      message: state.message,
                      onRetry: cubit.retry,
                    ),
                  ),
                  AppTextButton(
                    label: 'Back',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          );
        }
        if (state is QuizDone) {
          return Scaffold(
            backgroundColor: AppColors.surfaceBackground,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                  vertical: 24.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    Text(
                      '${state.correct} / ${state.answers.length}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingScreenTitle26,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      state.correct == state.answers.length
                          ? widget.grammarTopicId != null
                                ? 'Perfect. You understand this rule.'
                                : 'Perfect. These words are getting stronger.'
                          : widget.grammarTopicId != null
                          ? 'Good effort. Read the lesson again and retry.'
                          : 'Good effort. Missed words will come back soon.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyDefault15.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    AppPrimaryButton(
                      label: 'Done',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (state is QuizActive) {
          final answered = state.revealed;
          final ready = state.selected != null;
          return SetupLayout(
            current: state.index + 1,
            total: state.total,
            overline: 'PRACTICE',
            title: widget.title,
            subtitle: 'Pick the best answer.',
            body: [
              QuestionCard(
                question: state.question,
                selected: state.selected,
                revealed: answered,
                onSelect: cubit.select,
              ),
            ],
            footer: [
              Opacity(
                opacity: ready ? 1 : 0.5,
                child: AppPrimaryButton(
                  label: answered
                      ? (state.isLast ? 'Finish' : 'Next')
                      : 'Check',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (answered) {
                      cubit.advance();
                    } else if (ready) {
                      cubit.submit();
                    }
                  },
                ),
              ),
            ],
          );
        }
        return const QuizLoadingView(message: 'Preparing your questions…');
      },
    );
  }
}
