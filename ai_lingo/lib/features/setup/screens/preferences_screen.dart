import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_segmented_tabs.dart';
import 'package:ai_lingo/core/widgets/app_text_button.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/widgets/option_card.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpOption {
  final String mode;
  final String title;
  final String subtitle;
  final IconData icon;

  const HelpOption(this.mode, this.title, this.subtitle, this.icon);
}

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  static const List<int> minutes = [5, 10, 15, 20];

  static const List<HelpOption> helpOptions = [
    HelpOption(
      'guided',
      'Guided',
      'Sentence starters and hints',
      Icons.lightbulb_outline_rounded,
    ),
    HelpOption(
      'balanced',
      'Balanced',
      'Hints only when you ask',
      Icons.balance_rounded,
    ),
    HelpOption(
      'challenge',
      'Challenge',
      'Fewer hints, more of your own words',
      Icons.bolt_rounded,
    ),
  ];

  Future<void> finish(BuildContext context, {required bool useDefaults}) async {
    final draft = context.read<SetupCubit>().state;
    final learning = context.read<LearningCubit>();
    final navigator = Navigator.of(context);
    final chosen = useDefaults
        ? draft.copyWith(dailyMinutes: 10, helpMode: 'guided')
        : draft;
    await learning.saveProfile(chosen.toProfile());
    navigator.pushNamedAndRemoveUntil(Routes.planReady, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetupCubit>();
    return BlocBuilder<SetupCubit, SetupDraft>(
      builder: (context, draft) {
        final minuteIndex = minutes.indexOf(draft.dailyMinutes);
        return SetupLayout(
          current: 4,
          total: 4,
          overline: 'ONE LAST STEP',
          title: 'Make practice fit your day',
          subtitle: 'Both are optional and easy to change later.',
          body: [
            Text('Daily practice', style: AppTextStyles.labelStrong13),
            AppSegmentedTabs(
              labels: [for (final m in minutes) '$m min'],
              selectedIndex: minuteIndex < 0 ? 1 : minuteIndex,
              onChanged: (i) => cubit.setMinutes(minutes[i]),
            ),
            SizedBox(height: 4.h),
            Text(
              'How much help in a chat?',
              style: AppTextStyles.labelStrong13,
            ),
            for (final option in helpOptions)
              OptionCard(
                leading: IconBox(icon: option.icon, size: 44),
                title: option.title,
                subtitle: option.subtitle,
                selected: draft.helpMode == option.mode,
                onTap: () => cubit.setHelpMode(option.mode),
              ),
            Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: AppColors.surfaceBrandTint,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.h,
                children: [
                  Text(
                    'We’ll keep it comfortable',
                    style: AppTextStyles.labelStrong13,
                  ),
                  Text(
                    'New words arrive gradually, mixed with ones you already know.',
                    style: AppTextStyles.bodySmall13.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          footer: [
            AppPrimaryButton(
              label: 'Create my plan',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => finish(context, useDefaults: false),
            ),
            AppTextButton(
              label: 'Skip for now',
              onPressed: () => finish(context, useDefaults: true),
            ),
          ],
        );
      },
    );
  }
}
