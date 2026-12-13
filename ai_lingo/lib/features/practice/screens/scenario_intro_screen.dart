import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScenarioIntroScreen extends StatelessWidget {
  const ScenarioIntroScreen({super.key, required this.scenario});

  final Scenario scenario;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: 24.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16.h,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(14.r),
                        child: Container(
                          width: 44.w,
                          height: 44.w,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCardTint,
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: Center(
                            child: Image.asset(
                              AppAssets.arrowBackIcon,
                              width: 20.w,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(22.r),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBrandTint,
                          borderRadius: BorderRadius.circular(28.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 14.h,
                          children: [
                            Container(
                              width: 56.w,
                              height: 56.w,
                              decoration: BoxDecoration(
                                color: AppColors.neutralWhite,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Icon(
                                ScenarioIcons.of(scenario.icon),
                                color: AppColors.brandPrimary,
                              ),
                            ),
                            Text(
                              scenario.title,
                              style: AppTextStyles.headingHeroTitle26,
                            ),
                            Text(
                              '${scenario.categoryLabel} · ${scenario.level} · about ${scenario.estimatedMinutes} min',
                              style: AppTextStyles.labelBold14.copyWith(
                                color: AppColors.textStatLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'What you’ll do',
                        style: AppTextStyles.headingSectionTitle17,
                      ),
                      for (final task in scenario.steps)
                        Row(
                          spacing: 14.w,
                          children: [
                            Container(
                              width: 26.w,
                              height: 26.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.borderStrong,
                                  width: 2,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                task,
                                style: AppTextStyles.listStepText15,
                              ),
                            ),
                          ],
                        ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardTint,
                          borderRadius: BorderRadius.circular(18.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.h,
                          children: [
                            Text(
                              'Words you’ll meet',
                              style: AppTextStyles.labelStrong15,
                            ),
                            Text(
                              '${scenario.newWordsCount} new words are waiting for you. We’ll highlight them in the chat.',
                              style: AppTextStyles.captionRegular12.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        spacing: 12.w,
                        children: [
                          const Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.brandPrimary,
                          ),
                          Expanded(
                            child: Text(
                              'Guided mode is on. Hints are one tap away.',
                              style: AppTextStyles.bodyHint14.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              CustomButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  Routes.conversation,
                  arguments: scenario,
                ),
                buttonText: 'Start chat',
                buttonIcon: AppAssets.arrowRightIcon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
