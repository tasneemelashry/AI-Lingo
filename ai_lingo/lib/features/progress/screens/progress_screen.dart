import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BadgeInfo {
  final IconData icon;
  final String label;
  final bool earned;

  const BadgeInfo(this.icon, this.label, this.earned);
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  static const List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1'];
  static const double stepsPerLevel = 40;

  static String ago(DateTime date) {
    final today = DateTime.now();
    final days = DateTime(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    return '$days days ago';
  }

  @override
  Widget build(BuildContext context) {
    final learning = context.watch<LearningCubit>().state;
    final levelIndex = levels.indexOf(learning.profile.level);
    final atTop = levelIndex < 0 || levelIndex >= levels.length - 1;
    final from = levelIndex < 0 ? 'A2' : levels[levelIndex];
    final to = atTop ? 'C1' : levels[levelIndex + 1];
    final steps = learning.knownCount * 2 + learning.sessions.length * 3;
    final fraction = atTop ? 1.0 : (steps / stepsPerLevel).clamp(0.0, 1.0);
    final chatsLeft = ((1 - fraction) * stepsPerLevel / 3).ceil();
    final badges = [
      BadgeInfo(
        Icons.star_outline,
        'First\nchat',
        learning.sessions.isNotEmpty,
      ),
      BadgeInfo(Icons.book_outlined, '10 words', learning.words.length >= 10),
      BadgeInfo(Icons.access_time, '3-day\nrhythm', learning.streak >= 3),
      BadgeInfo(
        Icons.emoji_events_outlined,
        '5 chats',
        learning.sessions.length >= 5,
      ),
    ];
    final earned = badges.where((badge) => badge.earned).length;
    final nextBadge = badges.where((badge) => !badge.earned).toList();
    final minutes = learning.last7Minutes;
    final recent = learning.sessions.reversed.take(3).toList();
    final known = learning.knownCount;
    final inProgress = learning.learningCount;
    final fresh = learning.newCount;
    final empty = learning.words.isEmpty;
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 3,
        onTap: (i) => TabNavigation.go(context, i, current: 3),
      ),
      body: SafeArea(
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
              _eyebrow('PROGRESS'),
              Text(
                'Look how far you’ve\ncome',
                style: AppTextStyles.headingScreenTitle26.copyWith(
                  fontSize: 28.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Small chats add up. Here’s your journey.',
                style: AppTextStyles.bodyDefault15.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 18.h),
              Container(
                padding: EdgeInsets.all(20.r),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.brandPrimary,
                      AppColors.brandPrimaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(26.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _white('YOUR JOURNEY', 12),
                        _white(atTop ? from : '$from → $to', 20, bold: true),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 14.h,
                        backgroundColor: Colors.white30,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.badgeGold,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _white(
                      atTop
                          ? 'You’ve reached the top level. Keep practicing!'
                          : '${(fraction * 100).round()}% of the way there. About $chatsLeft more chats.',
                      13,
                      bold: true,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              InkWell(
                onTap: () => Navigator.pushNamed(context, Routes.progressTest),
                borderRadius: BorderRadius.circular(22.r),
                child: Container(
                  padding: EdgeInsets.all(18.r),
                  decoration: BoxDecoration(
                    color: learning.testDue
                        ? AppColors.badgeGoldBg
                        : AppColors.neutralWhite,
                    borderRadius: BorderRadius.circular(22.r),
                    border: Border.all(
                      color: learning.testDue
                          ? AppColors.badgeGold
                          : AppColors.borderDefault,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.fact_check_outlined,
                        color: AppColors.brandPrimary,
                        size: 28.sp,
                      ),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              learning.testDue
                                  ? 'Time for a level check'
                                  : 'Level check',
                              style: AppTextStyles.labelBold14,
                            ),
                            Text(
                              learning.testDue
                                  ? 'See if you’re ready for $to.'
                                  : learning.tests.isEmpty
                                  ? 'Study a few chats first, then check your level.'
                                  : learning.daysUntilTest == 0
                                  ? 'Complete a couple of chats to unlock the next one.'
                                  : 'Next check in ${learning.daysUntilTest} days. You can still take it now.',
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
              SizedBox(height: 16.h),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardHeader('Your badges', '$earned of ${badges.length}'),
                    SizedBox(height: 14.h),
                    Row(
                      children: [
                        for (final badge in badges)
                          _badge(
                            badge.earned ? badge.icon : Icons.lock_outline,
                            badge.label,
                            locked: !badge.earned,
                          ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      nextBadge.isEmpty
                          ? 'You earned every badge. Amazing!'
                          : 'Next badge: ${nextBadge.first.label.replaceAll('\n', ' ')}.',
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  _metric('${learning.sessions.length}', 'chats done'),
                  _metric('${learning.words.length}', 'words saved'),
                  _metric('${learning.activeDays7}', 'days this week'),
                ],
              ),
              SizedBox(height: 16.h),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardHeader(
                      'Minutes this week',
                      '${minutes.fold<double>(0, (a, b) => a + b).round()} min',
                    ),
                    SizedBox(height: 18.h),
                    SizedBox(
                      height: 110.h,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < minutes.length; i++)
                            _bar(minutes[i], learning.last7Labels[i]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => Navigator.pushReplacementNamed(
                        context,
                        Routes.vocabulary,
                      ),
                      child: _cardHeader('Your word bank', 'See words'),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        if (empty)
                          _segment(AppColors.borderDefault, 1)
                        else ...[
                          if (known > 0)
                            _segment(AppColors.vocabKnownAccent, known),
                          if (inProgress > 0)
                            _segment(AppColors.brandPrimarySoft, inProgress),
                          if (fresh > 0)
                            _segment(AppColors.vocabNewAccent, fresh),
                        ],
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        _wordCount(
                          'Known',
                          '$known',
                          AppColors.vocabKnownAccent,
                        ),
                        _wordCount(
                          'Learning',
                          '$inProgress',
                          AppColors.brandPrimarySoft,
                        ),
                        _wordCount('New', '$fresh', AppColors.vocabNewAccent),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.textPrimary,
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: AppColors.badgeGold,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: const Icon(
                        Icons.track_changes,
                        color: AppColors.badgeGoldIcon,
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _white('NEXT FOCUS', 11),
                          _white(
                            learning.reviewQueue.isNotEmpty
                                ? 'Review your ${learning.reviewQueue.length} due words'
                                : 'Start a chat and save new words',
                            14,
                            bold: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _cardHeader('Recent chats', ''),
                    SizedBox(height: 10.h),
                    if (recent.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        child: Text(
                          'Your finished chats will show up here.',
                          style: AppTextStyles.captionRegular12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      for (final r in recent)
                        _recent(
                          r.scenarioTitle,
                          ago(r.date),
                          '${r.minutes} min',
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

  static Widget _eyebrow(String t) => Padding(
    padding: EdgeInsets.only(bottom: 4.h),
    child: Text(
      t,
      style: AppTextStyles.labelStrong12.copyWith(
        color: AppColors.brandPrimary,
      ),
    ),
  );
  static Widget _white(String t, double s, {bool bold = false}) => Text(
    t,
    style: TextStyle(
      color: Colors.white,
      fontSize: s.sp,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
    ),
  );
  static Widget _cardHeader(String a, String b) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(a, style: AppTextStyles.optionLabel16),
      if (b.isNotEmpty)
        Text(
          b,
          style: AppTextStyles.labelStrong12.copyWith(
            color: AppColors.brandPrimary,
          ),
        ),
    ],
  );
  static Widget _badge(IconData i, String t, {bool locked = false}) => Expanded(
    child: Column(
      children: [
        Container(
          width: 54.w,
          height: 54.w,
          decoration: BoxDecoration(
            color: locked ? AppColors.surfaceBackground : AppColors.badgeGold,
            shape: BoxShape.circle,
            border: locked
                ? Border.all(color: AppColors.borderStrong, width: 2)
                : null,
          ),
          child: Icon(
            i,
            color: locked ? AppColors.textSecondary : AppColors.badgeGoldIcon,
            size: 25.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          t,
          textAlign: TextAlign.center,
          style: AppTextStyles.captionRegular12.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
  static Widget _metric(String n, String label) => Expanded(
    child: Container(
      margin: EdgeInsets.only(right: 6.w),
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceCardTint,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: [
          Text(
            n,
            style: AppTextStyles.headingScreenTitle26.copyWith(
              color: AppColors.brandPrimary,
              fontSize: 25.sp,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.captionRegular12,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
  static Widget _bar(double minutes, String label) => Column(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Container(
        width: 22.w,
        height: (minutes > 20 ? 20 : minutes) * 4.h + 6.h,
        decoration: BoxDecoration(
          color: minutes <= 0
              ? AppColors.borderDefault
              : AppColors.brandPrimary,
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
      SizedBox(height: 6.h),
      Text(
        label,
        style: AppTextStyles.captionRegular12.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    ],
  );
  static Widget _segment(Color c, int n) => Expanded(
    flex: n,
    child: Container(
      height: 14.h,
      margin: EdgeInsets.only(right: 4.w),
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(20.r),
      ),
    ),
  );
  static Widget _wordCount(String label, String n, Color c) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            SizedBox(width: 5.w),
            Text(
              label,
              style: AppTextStyles.captionRegular12.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Text(n, style: AppTextStyles.optionLabel16),
      ],
    ),
  );
  static Widget _recent(String a, String b, String c) => Padding(
    padding: EdgeInsets.symmetric(vertical: 10.h),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a, style: AppTextStyles.labelBold14),
                  Text(
                    b,
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              c,
              style: AppTextStyles.labelStrong12.copyWith(
                color: AppColors.brandPrimary,
              ),
            ),
          ],
        ),
        Divider(height: 12.h, color: AppColors.borderDefault),
      ],
    ),
  );
}
