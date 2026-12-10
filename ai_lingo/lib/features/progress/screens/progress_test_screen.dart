import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:ai_lingo/features/quiz/widgets/question_card.dart';
import 'package:ai_lingo/features/setup/screens/level_check_screen.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProgressTestScreen extends StatefulWidget {
  const ProgressTestScreen({super.key});

  @override
  State<ProgressTestScreen> createState() => _ProgressTestScreenState();
}

class _ProgressTestScreenState extends State<ProgressTestScreen> {
  bool finishing = false;

  void finish(QuizDone done) {
    if (finishing) return;
    finishing = true;
    final learning = context.read<LearningCubit>();
    final result = ProgressTestResult.evaluate(
      learning.state.profile.level,
      done.answers,
    );
    Navigator.pushReplacementNamed(
      context,
      Routes.progressResult,
      arguments: result,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<QuizCubit>();
    return BlocConsumer<QuizCubit, QuizState>(
      listener: (context, state) {
        if (state is QuizDone) finish(state);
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
        if (state is QuizActive) {
          final ready = state.selected != null;
          return SetupLayout(
            current: state.index + 1,
            total: state.total,
            overline: 'LEVEL CHECK',
            title: 'Show what you’ve learned',
            subtitle: 'Based on your words and grammar. No hints this time.',
            body: [
              QuestionCard(
                question: state.question,
                selected: state.selected,
                revealed: false,
                onSelect: cubit.select,
              ),
            ],
            footer: [
              Opacity(
                opacity: ready ? 1 : 0.5,
                child: AppPrimaryButton(
                  label: state.isLast ? 'Finish' : 'Continue',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    if (ready) cubit.submit();
                  },
                ),
              ),
              AppTextButton(
                label: 'Not now',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        }
        return const QuizLoadingView(message: 'Building your test…');
      },
    );
  }
}
