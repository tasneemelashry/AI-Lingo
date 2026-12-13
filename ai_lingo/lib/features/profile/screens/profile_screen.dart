import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/setup/models/level_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().currentUser;
    final name = user?.name?.isNotEmpty == true ? user!.name! : 'Learner';
    final learning = context.watch<LearningCubit>().state;
    final profile = learning.profile;
    final info = LevelInfo.of(profile.level);
    final help =
        profile.helpMode[0].toUpperCase() + profile.helpMode.substring(1);
    final interests = profile.interests.isEmpty
        ? 'Not set'
        : profile.interests.join(', ');
    final goals = profile.goals.isEmpty ? 'Not set' : profile.goals.join(', ');
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 4,
        onTap: (i) => TabNavigation.go(context, i, current: 4),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  24.h,
                  AppSpacing.screenH,
                  24.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PROFILE',
                      style: AppTextStyles.labelStrong12.copyWith(
                        color: AppColors.brandPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Your learning plan',
                      style: AppTextStyles.headingScreenTitle26.copyWith(
                        fontSize: 28.sp,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    Container(
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBrandTint.withValues(
                          alpha: .45,
                        ),
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 64.w,
                            height: 64.w,
                            decoration: const BoxDecoration(
                              color: AppColors.brandPrimary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'T',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26.sp,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: AppTextStyles.headingScreenTitle26
                                      .copyWith(fontSize: 20.sp),
                                ),
                                SizedBox(height: 5.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.vocabKnownBg,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  child: Text(
                                    '${info.code} · ${info.name}',
                                    style: AppTextStyles.labelStrong12.copyWith(
                                      color: AppColors.vocabKnownText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                Navigator.pushNamed(context, Routes.setup),
                            child: const Text('Edit'),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18.h),
                    AppCard(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                      child: Column(
                        children: [
                          _setting(
                            Icons.bar_chart,
                            'Level',
                            '${info.code} ${info.name}',
                          ),
                          _setting(Icons.send_outlined, 'Interests', interests),
                          _setting(Icons.track_changes, 'Goals', goals),
                          _setting(
                            Icons.access_time,
                            'Daily practice',
                            '${profile.dailyMinutes} min',
                          ),
                          _setting(
                            Icons.chat_bubble_outline,
                            'Chat help',
                            help,
                            last: true,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16.h),
                    InkWell(
                      onTap: () =>
                          Navigator.pushNamed(context, Routes.savedOffline),
                      child: Container(
                        padding: EdgeInsets.all(18.r),
                        decoration: BoxDecoration(
                          color: AppColors.vocabKnownBg,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.bookmark_border,
                              color: AppColors.vocabKnownText,
                              size: 28.sp,
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Saved words and lessons',
                                    style: AppTextStyles.labelBold14,
                                  ),
                                  Text(
                                    '${learning.words.length} words saved on this device.',
                                    style: AppTextStyles.captionRegular12
                                        .copyWith(
                                          color: AppColors.vocabKnownTextBody,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: AppColors.vocabKnownText,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    AppCard(
                      child: Row(
                        children: [
                          Icon(
                            Icons.lock_outline,
                            color: AppColors.brandPrimary,
                            size: 26.sp,
                          ),
                          SizedBox(width: 14.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Private by design',
                                  style: AppTextStyles.labelBold14,
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Your sign-in details and saved items are stored securely on this device.',
                                  style: AppTextStyles.captionRegular12
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                8.h,
                AppSpacing.screenH,
                16.h,
              ),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await context.read<AuthCubit>().signOut();
                  navigator.pushNamedAndRemoveUntil(
                    Routes.welcome,
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout, color: AppColors.statusDanger),
                label: Text(
                  'Sign out',
                  style: AppTextStyles.labelBold14.copyWith(
                    color: AppColors.statusDanger,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(double.infinity, 52.h),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.borderStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _setting(
    IconData icon,
    String title,
    String value, {
    bool last = false,
  }) => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: Column(
      children: [
        Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.surfaceBrandTint.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: AppColors.brandPrimary, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(value, style: AppTextStyles.labelBold14),
                ],
              ),
            ),
          ],
        ),
        if (!last) Divider(height: 16.h, color: AppColors.borderDefault),
      ],
    ),
  );
}
