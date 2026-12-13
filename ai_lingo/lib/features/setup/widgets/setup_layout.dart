import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/step_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupLayout extends StatelessWidget {
  final int current;
  final int total;
  final String overline;
  final String title;
  final String subtitle;
  final List<Widget> body;
  final List<Widget> footer;

  const SetupLayout({
    super.key,
    required this.current,
    required this.total,
    required this.overline,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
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
              Row(
                children: [
                  if (Navigator.of(context).canPop()) ...[
                    CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconSize: 14,
                      tooltip: 'Back',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    SizedBox(width: 12.w),
                  ],
                  Expanded(
                    child: StepProgressBar(current: current, total: total),
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(top: 20.h, bottom: 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12.h,
                    children: [
                      Text(
                        overline,
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      Text(title, style: AppTextStyles.headingScreenTitle26),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodyDefault15.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      ...body,
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6.h,
                children: footer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
