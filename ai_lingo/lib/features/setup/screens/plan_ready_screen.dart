import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/setup/models/level_info.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:ai_lingo/features/setup/widgets/plan_info_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PlanReadyScreen extends StatefulWidget {
  const PlanReadyScreen({super.key});

  @override
  State<PlanReadyScreen> createState() => _PlanReadyScreenState();
}

class _PlanReadyScreenState extends State<PlanReadyScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ScenariosCubit>().loadScenarios();
  }

  String joined(List<String> items, String fallback) {
    return items.isEmpty ? fallback : items.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.read<LearningCubit>().state.profile;
    final info = LevelInfo.of(profile.level);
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
                      Row(
                        spacing: 14.w,
                        children: [
                          Image.asset(AppAssets.appLogo, width: 62.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ALL SET',
                                style: AppTextStyles.tagOverline11.copyWith(
                                  color: AppColors.vocabKnownText,
                                ),
                              ),
                              Text(
                                'Your plan is ready',
                                style: AppTextStyles.headingPageTitle22,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Text(
                        'Here’s what we’ll build your chats around. You can change any of it later in Profile.',
                        style: AppTextStyles.bodyDefault15.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.neutralWhite,
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(color: AppColors.borderDefault),
                        ),
                        child: Column(
                          children: [
                            PlanInfoRow(
                              label: 'Level',
                              value: '${info.code} ${info.name}',
                            ),
                            Divider(
                              height: 24.h,
                              color: AppColors.borderDefault,
                            ),
                            PlanInfoRow(
                              label: 'Topics',
                              value: joined(profile.interests, 'Any'),
                            ),
                            Divider(
                              height: 24.h,
                              color: AppColors.borderDefault,
                            ),
                            PlanInfoRow(
                              label: 'Goals',
                              value: joined(profile.goals, 'Any'),
                            ),
                            Divider(
                              height: 24.h,
                              color: AppColors.borderDefault,
                            ),
                            PlanInfoRow(
                              label: 'Daily practice',
                              value: '${profile.dailyMinutes} minutes',
                            ),
                            Divider(
                              height: 24.h,
                              color: AppColors.borderDefault,
                            ),
                            PlanInfoRow(
                              label: 'Chat help',
                              value:
                                  profile.helpMode[0].toUpperCase() +
                                  profile.helpMode.substring(1),
                            ),
                          ],
                        ),
                      ),
                      BlocBuilder<ScenariosCubit, ScenariosState>(
                        builder: (context, state) {
                          return Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(16.r),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceBrandTint,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: state is ScenariosLoaded
                                ? Row(
                                    spacing: 16.w,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(left: 8.w),
                                        child: Icon(
                                          ScenarioIcons.of(
                                            state.scenarios.first.icon,
                                          ),
                                          color: AppColors.brandPrimary,
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Your first chat',
                                              style: AppTextStyles
                                                  .captionRegular12
                                                  .copyWith(
                                                    color:
                                                        AppColors.brandPrimary,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            Text(
                                              state.scenarios.first.title,
                                              style:
                                                  AppTextStyles.optionLabel16,
                                            ),
                                            Text(
                                              '${state.scenarios.first.estimatedMinutes} min',
                                              style: AppTextStyles
                                                  .captionRegular12
                                                  .copyWith(
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : state is ScenariosError
                                ? ErrorView(
                                    message: state.message,
                                    onRetry: () => context
                                        .read<ScenariosCubit>()
                                        .loadScenarios(),
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.brandPrimary,
                                    ),
                                  ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              BlocBuilder<ScenariosCubit, ScenariosState>(
                builder: (context, state) {
                  return CustomButton(
                    onPressed: state is ScenariosLoaded
                        ? () => Navigator.pushNamed(
                            context,
                            Routes.scenarioIntro,
                            arguments: state.scenarios.first,
                          )
                        : null,
                    buttonText: 'Start my first chat',
                    buttonIcon: AppAssets.arrowRightIcon,
                  );
                },
              ),
              SizedBox(height: 8.h),
              InkWell(
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.home,
                  (route) => false,
                ),
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Text(
                    'Go to home',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelBold14.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
