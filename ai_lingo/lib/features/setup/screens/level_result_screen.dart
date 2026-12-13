import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/models/level_info.dart';
import 'package:ai_lingo/features/setup/widgets/option_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LevelResultArgs {
  final String level;
  final String summary;

  const LevelResultArgs({required this.level, required this.summary});
}

class LevelResultScreen extends StatelessWidget {
  final LevelResultArgs args;

  const LevelResultScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final info = LevelInfo.of(args.level);
    final subtitle = args.summary.isEmpty
        ? 'That’s a solid base for everyday chats.'
        : args.summary;
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            24.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14.h,
                    children: [
                      Text(
                        'YOUR STARTING POINT',
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      Text(
                        'You’re at ${info.code}',
                        style: AppTextStyles.headingScreenTitle26,
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyDefault15.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      AppCard(
                        child: Row(
                          spacing: 14.w,
                          children: [
                            LevelBadge(code: info.code, size: 64),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    info.name,
                                    style: AppTextStyles.listTermTitle18,
                                  ),
                                  Text(
                                    info.description,
                                    style: AppTextStyles.bodySmall13.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceBrandTint,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Text(
                          'Your first chats will mix in words you already know, so you start with wins.',
                          style: AppTextStyles.bodySmall13.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              AppPrimaryButton(
                label: 'Use ${info.code}',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () {
                  context.read<SetupCubit>().setLevel(
                    info.code,
                    summary: args.summary,
                  );
                  Navigator.pushReplacementNamed(context, Routes.interests);
                },
              ),
              SizedBox(height: 4.h),
              AppTextButton(
                label: 'Choose a different level',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
