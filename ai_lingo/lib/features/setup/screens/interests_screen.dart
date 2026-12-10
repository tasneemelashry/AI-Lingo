import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/widgets/option_card.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InterestsScreen extends StatelessWidget {
  const InterestsScreen({super.key});

  static const List<String> topics = [
    'Technology',
    'Travel',
    'Work',
    'Study',
    'Food',
    'Daily life',
    'Business',
    'Entertainment',
  ];

  static const int minimum = 2;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetupCubit>();
    return BlocBuilder<SetupCubit, SetupDraft>(
      builder: (context, draft) {
        final count = draft.interests.length;
        final ready = count >= minimum;
        return SetupLayout(
          current: 2,
          total: 4,
          overline: 'MAKE IT RELEVANT',
          title: 'What would you like to talk about?',
          subtitle:
              'Choose a few topics. We use them to build chats that feel useful.',
          body: [
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final topic in topics)
                  ToggleChip(
                    label: topic,
                    selected: draft.interests.contains(topic),
                    onTap: () => cubit.toggleInterest(topic),
                  ),
              ],
            ),
          ],
          footer: [
            Center(
              child: Text(
                '$count selected · Choose at least $minimum',
                style: AppTextStyles.captionRegular12.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Opacity(
              opacity: ready ? 1 : 0.5,
              child: AppPrimaryButton(
                label: 'Continue',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: () {
                  if (ready) Navigator.pushNamed(context, Routes.goals);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
