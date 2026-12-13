import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/features/conversation/models/chat_summary.dart';
import 'package:ai_lingo/features/conversation/widgets/chat_hero.dart';
import 'package:ai_lingo/features/conversation/widgets/info_card.dart';
import 'package:ai_lingo/features/conversation/widgets/stat_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationCompleteScreen extends StatelessWidget {
  const ConversationCompleteScreen({
    super.key,
    this.summary,
    this.turns = 0,
    this.knownWords = 0,
    this.newWords = 0,
    this.badgeTitle = 'Chat finished',
    this.badgeSubtitle = 'Every chat builds your confidence.',
    this.nextTitle = 'Pick your next chat',
    this.nextSubtitle = 'Keep your streak going.',
  });

  final ChatSummary? summary;
  final int turns;
  final int knownWords;
  final int newWords;
  final String badgeTitle;
  final String badgeSubtitle;
  final String nextTitle;
  final String nextSubtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.neutralWhite,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  8.h,
                  AppSpacing.screenH,
                  16.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: CircleIconButton(
                        icon: Icons.close_rounded,
                        tooltip: 'Close',
                        alignment: Alignment.centerRight,
                        onTap: () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            Routes.home,
                            (route) => false,
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 10.h),
                    const ChatHero(),
                    SizedBox(height: 16.h),
                    Text(
                      'CHAT COMPLETE',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.tagOverline11.copyWith(
                        color: AppColors.brandPrimary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'You kept the chat going!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headingHeroTitle26,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'You practiced English in a real situation, all by yourself.\n'
                      'That’s real progress.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall13.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: StatCard(
                              value: '$turns',
                              label: 'turns',
                              bg: AppColors.surfaceBrandTint,
                              fg: AppColors.textStatLabel,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: StatCard(
                              value: '$knownWords',
                              label: 'known words used',
                              bg: AppColors.vocabKnownBg,
                              fg: AppColors.vocabKnownText,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: StatCard(
                              value: '$newWords',
                              label: 'new words',
                              bg: AppColors.vocabNewBg,
                              fg: AppColors.vocabNewText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 13.h),
                    InfoCard(
                      eyebrow: 'NEW BADGE',
                      title: badgeTitle,
                      subtitle: badgeSubtitle,
                      bg: AppColors.badgeGoldBg,
                      eyebrowColor: AppColors.badgeGoldIcon,
                      titleColor: AppColors.badgeGoldText,
                      subtitleColor: AppColors.badgeGoldText,
                      leading: Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: AppColors.neutralWhite,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.badgeGold,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          size: 20.sp,
                          color: AppColors.badgeGold,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    InfoCard(
                      eyebrow: 'UP NEXT',
                      title: nextTitle,
                      subtitle: nextSubtitle,
                      bg: AppColors.textPrimary,
                      eyebrowColor: AppColors.badgeGold,
                      titleColor: AppColors.neutralWhite,
                      subtitleColor: AppColors.textOnPrimaryMuted,
                      leading: Container(
                        width: 38.r,
                        height: 38.r,
                        decoration: BoxDecoration(
                          color: AppColors.badgeGold,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 18.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenH,
                0,
                AppSpacing.screenH,
                16.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 16.h),
                  AppPrimaryButton(
                    label: 'See my feedback',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        Routes.feedback,
                        arguments: summary,
                      );
                    },
                  ),
                  SizedBox(height: 4.h),
                  AppTextButton(
                    label: 'Back to home',
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        Routes.home,
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
