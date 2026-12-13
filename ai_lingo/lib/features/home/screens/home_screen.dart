import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/home/widgets/explore_card.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/home/widgets/goal_card.dart';
import 'package:ai_lingo/features/home/widgets/picked_scenario_card.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/home/widgets/week_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ScenariosCubit>().loadIfNeeded();
  }

  void onNavTap(BuildContext context, int index) {
    TabNavigation.go(context, index, current: 0);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.read<AuthCubit>().currentUser?.name;
    final firstLetter = name == null || name.isEmpty
        ? '?'
        : name[0].toUpperCase();
    final learning = context.watch<LearningCubit>().state;
    final known = learning.words.where((w) => w.isKnown).toList();
    final dueCount = learning.reviewQueue.length;
    final total = learning.words.length;
    final milestone = total < 10 ? 10 : ((total ~/ 10) + 1) * 10;
    final left = milestone - total;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        onTap: (index) => onNavTap(context, index),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.screenH,
            vertical: 20.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16.h,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ready for a short chat?',
                        style: AppTextStyles.captionRegular12.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        name == null || name.isEmpty ? 'Hi!' : 'Hi, $name',
                        style: AppTextStyles.headingPageTitle22,
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => onNavTap(context, 4),
                    borderRadius: BorderRadius.circular(22.r),
                    child: CircleAvatar(
                      radius: 22.r,
                      backgroundColor: AppColors.surfaceBrandTint,
                      child: Text(
                        firstLetter,
                        style: AppTextStyles.levelCode16.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 10.w,
                children: [
                  Image.asset(AppAssets.appLogo, width: 40.w),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: AppColors.neutralWhite,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Text(
                        known.isNotEmpty
                            ? 'You already know ${known.length} ${known.length == 1 ? 'word' : 'words'} you saved. You’re ahead of the game!'
                            : total > 0
                            ? 'You have $total saved ${total == 1 ? 'word' : 'words'}. A quick review will make them stick.'
                            : 'Start a short chat and save your first words.',
                        style: AppTextStyles.bodySmall13,
                      ),
                    ),
                  ),
                ],
              ),
              if (learning.testDue)
                InkWell(
                  onTap: () =>
                      Navigator.pushNamed(context, Routes.progressTest),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppColors.badgeGoldBg,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: AppColors.badgeGold),
                    ),
                    child: Row(
                      spacing: 12.w,
                      children: [
                        const Icon(
                          Icons.fact_check_outlined,
                          color: AppColors.brandPrimary,
                        ),
                        Expanded(
                          child: Text(
                            'Time for a level check. See if you’re ready to move up.',
                            style: AppTextStyles.labelStrong13,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.brandPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              GoalCard(
                done: learning.todayMinutes,
                total: learning.profile.dailyMinutes,
              ),
              const PickedScenarioCard(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Explore scenarios',
                    style: AppTextStyles.headingSectionTitle17,
                  ),
                  InkWell(
                    onTap: () => Navigator.pushReplacementNamed(
                      context,
                      Routes.practice,
                    ),
                    child: Text(
                      'See all',
                      style: AppTextStyles.labelBold14.copyWith(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              BlocBuilder<ScenariosCubit, ScenariosState>(
                builder: (context, state) {
                  if (state is! ScenariosLoaded) return const SizedBox();
                  final topics = <String, Scenario>{};
                  for (final scenario in state.scenarios) {
                    topics.putIfAbsent(scenario.categoryLabel, () => scenario);
                  }
                  return Row(
                    spacing: 12.w,
                    children: [
                      for (final topic in topics.entries.take(3))
                        ExploreCard(
                          icon: ScenarioIcons.of(topic.value.icon),
                          title: topic.key,
                          onTap: () => Navigator.pushReplacementNamed(
                            context,
                            Routes.practice,
                          ),
                        ),
                    ],
                  );
                },
              ),
              WeekChart(
                days: learning.last7Labels,
                minutes: learning.last7Minutes,
              ),
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.neutralWhite,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.borderDefault),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10.h,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Next milestone: $milestone words',
                          style: AppTextStyles.labelStrong13,
                        ),
                        Text(
                          '$total / $milestone',
                          style: AppTextStyles.labelStrong13.copyWith(
                            color: AppColors.vocabKnownText,
                          ),
                        ),
                      ],
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: LinearProgressIndicator(
                        value: total / milestone,
                        minHeight: 10.h,
                        backgroundColor: AppColors.surfaceBrandTint,
                        color: AppColors.vocabKnownAccent,
                      ),
                    ),
                    Text(
                      'Just $left more ${left == 1 ? 'word' : 'words'}. Save them in your next chat.',
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, Routes.grammar),
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.neutralWhite,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Row(
                    spacing: 12.w,
                    children: [
                      const IconBox(icon: Icons.spellcheck_rounded, size: 48),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Grammar for ${learning.profile.level}',
                              style: AppTextStyles.labelStrong15,
                            ),
                            Text(
                              'Short lessons with examples and practice.',
                              style: AppTextStyles.captionRegular12.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.brandPrimary,
                      ),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, Routes.reviewWords),
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.neutralWhite,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.borderDefault),
                  ),
                  child: Row(
                    spacing: 12.w,
                    children: [
                      const IconBox(icon: Icons.menu_book_outlined, size: 48),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dueCount == 0
                                  ? 'No words to review yet'
                                  : '$dueCount ${dueCount == 1 ? 'word' : 'words'} ready to review',
                              style: AppTextStyles.labelStrong15,
                            ),
                            Text(
                              dueCount == 0
                                  ? 'Save words in a chat to see them here.'
                                  : 'A 3-minute refresh keeps them fresh.',
                              style: AppTextStyles.captionRegular12.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.brandPrimary,
                      ),
                    ],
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
