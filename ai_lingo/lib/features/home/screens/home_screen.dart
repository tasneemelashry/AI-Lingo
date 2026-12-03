import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/home/widgets/explore_card.dart';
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

  Future<void> signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthCubit>().signOut();
    navigator.pushNamedAndRemoveUntil(Routes.welcome, (route) => false);
  }

  void onNavTap(BuildContext context, int index) {
    if (index == 1) {
      Navigator.pushReplacementNamed(context, Routes.practice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = context.read<AuthCubit>().currentUser?.name;
    final firstLetter = name == null || name.isEmpty
        ? '?'
        : name[0].toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
        onTap: (index) => onNavTap(context, index),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.r),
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
                    onTap: () => signOut(context),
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
                        'You already know 2 words from today’s café chat. You’re ahead of the game!',
                        style: AppTextStyles.bodySmall13,
                      ),
                    ),
                  ),
                ],
              ),
              const GoalCard(done: 6, total: 10),
              const PickedScenarioCard(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Explore scenarios',
                    style: AppTextStyles.headingSectionTitle17,
                  ),
                  InkWell(
                    onTap: () =>
                        Navigator.pushReplacementNamed(context, Routes.practice),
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
              const WeekChart(),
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
                          'Next milestone: 50 words',
                          style: AppTextStyles.labelStrong13,
                        ),
                        Text(
                          '42 / 50',
                          style: AppTextStyles.labelStrong13.copyWith(
                            color: AppColors.vocabKnownText,
                          ),
                        ),
                      ],
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: LinearProgressIndicator(
                        value: 42 / 50,
                        minHeight: 10.h,
                        backgroundColor: AppColors.surfaceBrandTint,
                        color: AppColors.vocabKnownAccent,
                      ),
                    ),
                    Text(
                      'Just 8 more words. Two chats should do it.',
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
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
                            '8 words ready to review',
                            style: AppTextStyles.labelStrong15,
                          ),
                          Text(
                            'A 3-minute refresh keeps them fresh.',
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
            ],
          ),
        ),
      ),
    );
  }
}
