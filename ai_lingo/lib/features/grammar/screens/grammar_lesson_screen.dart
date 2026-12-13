import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/card_header.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/grammar/models/grammar_lesson.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GrammarLessonScreen extends StatefulWidget {
  final GrammarTopic topic;

  const GrammarLessonScreen({super.key, required this.topic});

  @override
  State<GrammarLessonScreen> createState() => _GrammarLessonScreenState();
}

class _GrammarLessonScreenState extends State<GrammarLessonScreen> {
  GrammarLesson? lesson;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final learning = context.read<LearningCubit>();
    final ai = context.read<AiService>();
    final topic = widget.topic;
    final cached = learning.cachedLesson(topic.id, topic.level);
    if (cached != null) {
      setState(() => lesson = cached);
      return;
    }
    setState(() => error = null);
    try {
      final created = await ai.generateGrammarLesson(
        GrammarRequest(
          level: topic.level,
          topic: topic.title,
          interests: learning.state.profile.interests,
        ),
      );
      await learning.cacheLesson(topic.id, topic.level, created);
      if (!mounted) return;
      setState(() => lesson = created);
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'Something went wrong. Please try again.');
    }
  }

  Widget section(String title, List<Widget> children) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          CardHeader(title: title),
          ...children,
        ],
      ),
    );
  }

  Widget body(GrammarLesson lesson) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        Container(
          padding: EdgeInsets.all(18.r),
          decoration: BoxDecoration(
            color: AppColors.brandPrimary,
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.h,
            children: [
              Text(
                '${widget.topic.level} · THE RULE',
                style: AppTextStyles.tagOverline11.copyWith(
                  color: AppColors.textOnPrimaryMuted,
                ),
              ),
              Text(
                lesson.rule,
                style: AppTextStyles.bodyDefault15.copyWith(
                  color: AppColors.neutralWhite,
                ),
              ),
              if (lesson.form.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: AppColors.brandPrimaryDark,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    lesson.form,
                    style: AppTextStyles.labelStrong13.copyWith(
                      color: AppColors.badgeGold,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (lesson.points.isNotEmpty)
          section('Key points', [
            for (final point in lesson.points)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8.w,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Icon(
                      Icons.circle,
                      size: 6.r,
                      color: AppColors.brandPrimary,
                    ),
                  ),
                  Expanded(
                    child: Text(point, style: AppTextStyles.bodySmall13),
                  ),
                ],
              ),
          ]),
        section('Examples', [
          for (final example in lesson.examples)
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardTint,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2.h,
                children: [
                  Text(example.sentence, style: AppTextStyles.labelStrong13),
                  if (example.note.isNotEmpty)
                    Text(
                      example.note,
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
        ]),
        if (lesson.mistakes.isNotEmpty)
          section('Common mistakes', [
            for (final mistake in lesson.mistakes)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3.h,
                children: [
                  Row(
                    spacing: 6.w,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        color: AppColors.statusDanger,
                        size: 16,
                      ),
                      Expanded(
                        child: Text(
                          mistake.wrong,
                          style: AppTextStyles.bodySmall13.copyWith(
                            color: AppColors.statusDanger,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    spacing: 6.w,
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        color: AppColors.vocabKnownAccent,
                        size: 16,
                      ),
                      Expanded(
                        child: Text(
                          mistake.right,
                          style: AppTextStyles.labelStrong13,
                        ),
                      ),
                    ],
                  ),
                  if (mistake.why.isNotEmpty)
                    Text(
                      mistake.why,
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  SizedBox(height: 6.h),
                ],
              ),
          ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = lesson;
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
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      widget.topic.title,
                      style: AppTextStyles.headingSectionTitle17,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Expanded(
                child: current != null
                    ? SingleChildScrollView(child: body(current))
                    : error != null
                    ? ErrorView(message: error!, onRetry: load)
                    : const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandPrimary,
                        ),
                      ),
              ),
              if (current != null) ...[
                SizedBox(height: 12.h),
                AppPrimaryButton(
                  label: 'Practice this rule',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.grammarPractice,
                    arguments: widget.topic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
