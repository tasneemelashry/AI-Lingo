import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/widgets/option_card.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GoalOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const GoalOption(this.title, this.subtitle, this.icon);
}

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  static const List<GoalOption> goals = [
    GoalOption(
      'Conversation',
      'Keep a chat going naturally',
      Icons.chat_bubble_outline_rounded,
    ),
    GoalOption(
      'Vocabulary',
      'Learn and reuse useful words',
      Icons.menu_book_outlined,
    ),
    GoalOption('Grammar', 'Build correct sentences', Icons.spellcheck_rounded),
    GoalOption(
      'Everyday communication',
      'Handle daily situations',
      Icons.forum_outlined,
    ),
    GoalOption(
      'Work and interviews',
      'Prepare for professional chats',
      Icons.work_outline_rounded,
    ),
    GoalOption(
      'Travel',
      'Get around with confidence',
      Icons.flight_takeoff_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetupCubit>();
    return BlocBuilder<SetupCubit, SetupDraft>(
      builder: (context, draft) {
        final count = draft.goals.length;
        final ready = count > 0;
        return SetupLayout(
          current: 3,
          total: 4,
          overline: 'FOCUS YOUR LEARNING',
          title: 'What do you want to improve?',
          subtitle:
              'Select your priorities. Your chats will balance these skills.',
          body: [
            for (final goal in goals)
              OptionCard(
                leading: IconBox(icon: goal.icon, size: 48),
                title: goal.title,
                subtitle: goal.subtitle,
                selected: draft.goals.contains(goal.title),
                onTap: () => cubit.toggleGoal(goal.title),
              ),
          ],
          footer: [
            Center(
              child: Text(
                '$count selected',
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
                  if (ready) Navigator.pushNamed(context, Routes.preferences);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
