import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProgressResultScreen extends StatefulWidget {
  const ProgressResultScreen({super.key, required this.result});

  final ProgressTestResult result;

  @override
  State<ProgressResultScreen> createState() => _ProgressResultScreenState();
}

class _ProgressResultScreenState extends State<ProgressResultScreen> {
  @override
  void initState() {
    super.initState();
    record(widget.result.level);
  }

  Future<void> record(String newLevel) async {
    final result = widget.result;
    final learning = context.read<LearningCubit>();
    await learning.recordTest(
      TestRecord(
        at: DateTime.now().millisecondsSinceEpoch,
        level: result.level,
        newLevel: newLevel,
        currentPercent: result.currentPercent,
        nextPercent: result.nextPercent,
        outcome: result.outcome.name,
      ),
    );
  }

  Future<void> promote() async {
    final next = widget.result.nextLevel;
    final learning = context.read<LearningCubit>();
    final scenarios = context.read<ScenariosCubit>();
    final navigator = Navigator.of(context);
    if (next != null) {
      await learning.changeLevel(next);
      scenarios.loadScenarios();
    }
    navigator.pushNamedAndRemoveUntil(Routes.home, (route) => false);
  }

  void goHome() {
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
  }

  String kindName(String kind) {
    switch (kind) {
      case 'meaning':
        return 'word meanings';
      case 'usage':
        return 'using words in sentences';
      case 'error':
        return 'spotting correct grammar';
      default:
        return 'filling the right word';
    }
  }

  Widget bar(String label, int percent, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6.h,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.labelBold14),
            Text(
              '$percent%',
              style: AppTextStyles.labelStrong13.copyWith(color: color),
            ),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 10.h,
            backgroundColor: AppColors.borderDefault,
            color: color,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final next = result.nextLevel;
    final promoted = result.outcome == TestOutcome.promote;
    final review = result.outcome == TestOutcome.review;
    final title = promoted
        ? 'You’re ready for $next'
        : review
        ? 'Let’s strengthen $level first'
        : next == null
        ? 'You’re at the top level'
        : 'Stay at $level a little longer';
    final message = promoted
        ? 'You handled $level material very well and showed you can take on $next.'
        : review
        ? 'Some $level topics still need practice. A short review will help a lot.'
        : next == null
        ? 'Keep practicing to stay sharp.'
        : 'You’re doing well. A bit more practice and you’ll be ready for $next.';
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            24.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14.h,
                    children: [
                      Text(
                        'YOUR LEVEL CHECK',
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      Text(title, style: AppTextStyles.headingScreenTitle26),
                      Text(
                        message,
                        style: AppTextStyles.bodyDefault15.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14.h,
                          children: [
                            Text(
                              '${result.correct} of ${result.total} correct',
                              style: AppTextStyles.labelStrong15,
                            ),
                            bar(
                              '$level material',
                              result.currentPercent,
                              AppColors.brandPrimary,
                            ),
                            if (next != null)
                              bar(
                                '$next preview',
                                result.nextPercent,
                                AppColors.vocabKnownAccent,
                              ),
                          ],
                        ),
                      ),
                      if (result.weakKinds.isNotEmpty)
                        Container(
                          padding: EdgeInsets.all(14.r),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceBrandTint,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Text(
                            'Worth practicing: ${result.weakKinds.map(kindName).join(', ')}.',
                            style: AppTextStyles.bodySmall13,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              if (promoted) ...[
                AppPrimaryButton(
                  label: 'Move up to $next',
                  trailingIcon: Icons.arrow_forward_rounded,
                  onPressed: promote,
                ),
                AppTextButton(
                  label: 'Stay at $level for now',
                  onPressed: goHome,
                ),
              ] else ...[
                AppPrimaryButton(
                  label: review ? 'Review grammar' : 'Keep practicing',
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    review ? Routes.grammar : Routes.home,
                    (route) => route.settings.name == Routes.home,
                  ),
                ),
                AppTextButton(label: 'Back to home', onPressed: goHome),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String get level => widget.result.level;
}
