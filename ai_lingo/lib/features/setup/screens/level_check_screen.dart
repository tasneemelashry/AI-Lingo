import 'dart:math';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/level_estimate.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:ai_lingo/features/quiz/widgets/question_card.dart';
import 'package:ai_lingo/features/setup/screens/level_result_screen.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LevelCheckScreen extends StatefulWidget {
  const LevelCheckScreen({super.key});

  @override
  State<LevelCheckScreen> createState() => _LevelCheckScreenState();
}

class _LevelCheckScreenState extends State<LevelCheckScreen> {
  bool finishing = false;

  static const List<String> levelByScore = ['A1', 'A1', 'A2', 'B1', 'B2', 'C1'];

  Future<void> finish(QuizDone done) async {
    if (finishing) return;
    setState(() => finishing = true);
    final ai = context.read<AiService>();
    final navigator = Navigator.of(context);
    // Score-based level, scaled to however many questions there are.
    final total = done.answers.isEmpty ? 1 : done.answers.length;
    final scoreIndex = min(
      (done.correct * 5 / total).round(),
      levelByScore.length - 1,
    );
    var level = levelByScore[scoreIndex];
    var summary = '';
    try {
      final estimate = await ai.estimateLevel(
        done.answers
            .map(
              (a) => AssessmentAnswer(
                question: a.question.prompt,
                answer: a.chosenText,
                isCorrect: a.isCorrect,
                level: a.question.level,
              ),
            )
            .toList(),
      );
      // Trust the AI only when it stays within one level of the score.
      final levels = QuestionRequest.levels;
      final scoreLevel = levels.indexOf(level);
      final aiLevel = levels.indexOf(estimate.level);
      if (aiLevel >= 0) {
        final close = aiLevel.clamp(scoreLevel - 1, scoreLevel + 1).toInt();
        level = levels[close];
        if (close == aiLevel) summary = estimate.summary;
      }
    } catch (e) {
      summary = '';
    }
    if (!mounted) return;
    navigator.pushReplacementNamed(
      Routes.levelResult,
      arguments: LevelResultArgs(level: level, summary: summary),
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
        if (finishing) {
          return const QuizLoadingView(message: 'Checking your answers…');
        }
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
                    label: 'Skip the check',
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
            overline: 'QUICK CHECK',
            title: 'Choose the correct word',
            subtitle:
                'No pressure. This only helps us pick your starting point.',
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
                label: 'Skip the check',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        }
        return const QuizLoadingView(message: 'Preparing your questions…');
      },
    );
  }
}

class QuizLoadingView extends StatelessWidget {
  final String message;

  const QuizLoadingView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            const CircularProgressIndicator(color: AppColors.brandPrimary),
            Text(
              message,
              style: AppTextStyles.bodyDefault15.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
