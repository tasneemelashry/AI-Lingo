import 'package:ai_lingo/core/constants/scenario_icons.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScenarioCard extends StatelessWidget {
  const ScenarioCard({
    super.key,
    required this.scenario,
    required this.onTap,
    this.isPicked = false,
  });

  final Scenario scenario;
  final void Function() onTap;
  final bool isPicked;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.neutralWhite,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isPicked ? AppColors.brandPrimary : AppColors.borderDefault,
            width: isPicked ? 2 : 1,
          ),
        ),
        child: Row(
          spacing: 14.w,
          children: [
            IconBox(icon: ScenarioIcons.of(scenario.icon)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.h,
                children: [
                  if (isPicked)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBrandTint,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        'PICKED FOR YOU',
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  Text(scenario.title, style: AppTextStyles.listWordTerm15),
                  Text(
                    '${scenario.categoryLabel} · ${scenario.level} · ${scenario.estimatedMinutes} min · ${scenario.newWordsCount} new words',
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
