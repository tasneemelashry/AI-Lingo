import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuestionCard extends StatelessWidget {
  final QuizQuestion question;
  final int? selected;
  final bool revealed;
  final ValueChanged<int> onSelect;

  const QuestionCard({
    super.key,
    required this.question,
    required this.selected,
    required this.revealed,
    required this.onSelect,
  });

  static const String blank = '___';

  InlineSpan promptSpan() {
    final base = AppTextStyles.quizSentence20.copyWith(
      color: AppColors.textPrimary,
    );
    final prompt = question.prompt;
    final at = prompt.indexOf(blank);
    if (at < 0) return TextSpan(text: prompt, style: base);
    final chosen = selected == null ? '_____' : question.options[selected!];
    return TextSpan(
      style: base,
      children: [
        TextSpan(text: prompt.substring(0, at)),
        TextSpan(
          text: chosen,
          style: base.copyWith(
            color: AppColors.brandPrimary,
            decoration: TextDecoration.underline,
          ),
        ),
        TextSpan(text: prompt.substring(at + blank.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: AppColors.neutralWhite,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Text.rich(promptSpan()),
        ),
        for (var i = 0; i < question.options.length; i++)
          QuizOption(
            label: question.options[i],
            state: optionState(i),
            onTap: () => onSelect(i),
          ),
        if (revealed && question.explanation.isNotEmpty)
          Container(
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColors.surfaceBrandTint,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              question.explanation,
              style: AppTextStyles.bodySmall13.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
      ],
    );
  }

  QuizOptionState optionState(int i) {
    if (revealed) {
      if (i == question.answerIndex) return QuizOptionState.correct;
      if (i == selected) return QuizOptionState.wrong;
      return QuizOptionState.idle;
    }
    return i == selected ? QuizOptionState.selected : QuizOptionState.idle;
  }
}

enum QuizOptionState { idle, selected, correct, wrong }

class QuizOption extends StatelessWidget {
  final String label;
  final QuizOptionState state;
  final VoidCallback onTap;

  const QuizOption({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color border;
    final Color fill;
    switch (state) {
      case QuizOptionState.selected:
        border = AppColors.brandPrimary;
        fill = AppColors.surfaceBrandTint;
      case QuizOptionState.correct:
        border = AppColors.vocabKnownAccent;
        fill = AppColors.vocabKnownBg;
      case QuizOptionState.wrong:
        border = AppColors.statusDanger;
        fill = AppColors.statusDanger.withValues(alpha: 0.08);
      case QuizOptionState.idle:
        border = AppColors.borderDefault;
        fill = AppColors.neutralWhite;
    }
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16.r),
      side: BorderSide(
        color: border,
        width: state == QuizOptionState.idle ? 1 : 1.6,
      ),
    );
    return Material(
      color: fill,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          child: Row(
            children: [
              Expanded(
                child: Text(label, style: AppTextStyles.optionLabel16),
              ),
              if (state == QuizOptionState.correct)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.vocabKnownAccent,
                  size: 22.sp,
                ),
              if (state == QuizOptionState.wrong)
                Icon(
                  Icons.cancel_rounded,
                  color: AppColors.statusDanger,
                  size: 22.sp,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
