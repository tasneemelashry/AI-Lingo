import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NoConnectionScreen extends StatelessWidget {
  const NoConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        onTap: (i) => TabNavigation.go(context, i, current: 1),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            16.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12.h,
                      children: [
                        Container(
                          width: 112.w,
                          height: 112.w,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceBrandTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.wifi_off_rounded,
                            color: AppColors.brandPrimaryDark,
                            size: 44.sp,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          'AI chats need a connection',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.headingScreenTitle26,
                        ),
                        Text(
                          'You’re offline right now. Your saved words and lessons still work.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyDefault15.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CustomButton(
                onPressed: () =>
                    Navigator.pushNamed(context, Routes.savedOffline),
                buttonText: 'Open saved items',
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, Routes.practice),
                child: Text(
                  'Try again',
                  style: AppTextStyles.labelBold14.copyWith(
                    color: AppColors.brandPrimary,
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
