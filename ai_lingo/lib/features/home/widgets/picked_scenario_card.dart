import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PickedScenarioCard extends StatelessWidget {
  const PickedScenarioCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild when a chat is finished so the suggestion moves on.
    context.select<LearningCubit, int>((c) => c.state.sessions.length);
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.neutralWhite,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: BlocBuilder<ScenariosCubit, ScenariosState>(
        builder: (context, state) {
          if (state is ScenariosLoaded) {
            final scenario = context.read<ScenariosCubit>().pick(
              state.scenarios,
            )!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14.h,
              children: [
                Row(
                  spacing: 12.w,
                  children: [
                    IconBox(
                      icon: ScenarioIcons.of(scenario.icon),
                      size: 52,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PICKED FOR YOU',
                            style: AppTextStyles.tagOverline11.copyWith(
                              color: AppColors.brandPrimary,
                            ),
                          ),
                          Text(
                            scenario.title,
                            style: AppTextStyles.listTermTitle18,
                          ),
                          Text(
                            '${scenario.categoryLabel} · ${scenario.level} · about ${scenario.estimatedMinutes} min',
                            style: AppTextStyles.captionRegular12.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.all(14.r),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardTint,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    '${scenario.newWordsCount} new words are waiting for you in this chat.',
                    style: AppTextStyles.bodySmall13.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                CustomButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    Routes.scenarioIntro,
                    arguments: scenario,
                  ),
                  buttonText: 'Start chat',
                  buttonIcon: AppAssets.arrowRightIcon,
                ),
              ],
            );
          }
          if (state is ScenariosError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<ScenariosCubit>().loadScenarios(),
            );
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 40.h),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.brandPrimary),
            ),
          );
        },
      ),
    );
  }
}
