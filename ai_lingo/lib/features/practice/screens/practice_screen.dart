import 'dart:async';
import 'dart:io';
import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:ai_lingo/features/practice/widgets/scenario_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  String selectedFilter = 'All';

  void onNavTap(int index) {
    TabNavigation.go(context, index, current: 1);
  }

  @override
  void initState() {
    super.initState();
    context.read<ScenariosCubit>().loadIfNeeded();
  }

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<void> showNoConnectionIfOffline(ScenariosState state) async {
    if (state is! ScenariosError) return;
    if (await hasInternet()) return;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.noConnection);
  }

  void openScenario(Scenario scenario) {
    Navigator.pushNamed(context, Routes.scenarioIntro, arguments: scenario);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ScenariosCubit, ScenariosState>(
      listener: (_, state) => showNoConnectionIfOffline(state),
      child: Scaffold(
        backgroundColor: AppColors.surfaceBackground,
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: 1,
          onTap: onNavTap,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.screenH,
              vertical: 20.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12.h,
              children: [
                Text(
                  'PRACTICE',
                  style: AppTextStyles.tagOverline11.copyWith(
                    color: AppColors.brandPrimary,
                  ),
                ),
                Text(
                  'Pick a situation to practice',
                  style: AppTextStyles.headingHeroTitle26,
                ),
                Text(
                  'Chats are matched to your level and interests.',
                  style: AppTextStyles.bodyHint14.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                BlocBuilder<ScenariosCubit, ScenariosState>(
                  builder: (context, state) {
                    if (state is! ScenariosLoaded) return const SizedBox();
                    final filters = [
                      'All',
                      ...state.scenarios.map((s) => s.categoryLabel).toSet(),
                    ];
                    return SizedBox(
                      height: 40.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(width: 8.w),
                        itemBuilder: (context, index) => InkWell(
                          onTap: () =>
                              setState(() => selectedFilter = filters[index]),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: filters[index] == selectedFilter
                                  ? AppColors.brandPrimary
                                  : AppColors.neutralWhite,
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: AppColors.borderDefault,
                              ),
                            ),
                            child: Text(
                              filters[index],
                              style: AppTextStyles.filterChipLabel13.copyWith(
                                color: filters[index] == selectedFilter
                                    ? AppColors.neutralWhite
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                BlocBuilder<ScenariosCubit, ScenariosState>(
                  builder: (context, state) {
                    if (state is ScenariosLoaded) {
                      final scenarios = state.scenarios
                          .where(
                            (scenario) =>
                                selectedFilter == 'All' ||
                                scenario.categoryLabel == selectedFilter,
                          )
                          .toList();
                      if (scenarios.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.all(24.r),
                          child: Text(
                            'No chats in this topic yet.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyDefault15.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      }
                      final picked = context.read<ScenariosCubit>().pick(
                        state.scenarios,
                      );
                      return Column(
                        spacing: 12.h,
                        children: [
                          for (final scenario in scenarios)
                            ScenarioCard(
                              scenario: scenario,
                              isPicked: scenario == picked,
                              onTap: () => openScenario(scenario),
                            ),
                        ],
                      );
                    }
                    if (state is ScenariosError) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.h),
                        child: ErrorView(
                          message: state.message,
                          onRetry: () =>
                              context.read<ScenariosCubit>().loadScenarios(),
                        ),
                      );
                    }
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    );
                  },
                ),
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.vocabKnownBg,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12.w,
                    children: [
                      Image.asset(
                        AppAssets.downloadIcon,
                        width: 20.w,
                        color: AppColors.vocabKnownText,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lessons you save work offline',
                              style: AppTextStyles.labelBold14.copyWith(
                                color: AppColors.vocabKnownText,
                              ),
                            ),
                            Text(
                              'New chats need a connection. Saved ones don’t.',
                              style: AppTextStyles.bodySmall13.copyWith(
                                color: AppColors.vocabKnownTextBody,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
