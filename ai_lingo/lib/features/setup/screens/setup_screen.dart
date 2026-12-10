import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/icon_box.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/models/level_info.dart';
import 'package:ai_lingo/features/setup/widgets/option_card.dart';
import 'package:ai_lingo/features/setup/widgets/setup_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SetupCubit>().begin(
      context.read<LearningCubit>().state.profile,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SetupCubit>();
    return BlocBuilder<SetupCubit, SetupDraft>(
      builder: (context, draft) => SetupLayout(
        current: 1,
        total: 4,
        overline: 'LET’S PERSONALIZE YOUR PRACTICE',
        title: 'What’s your current level?',
        subtitle: 'Pick the one that feels closest. You can change it later.',
        body: [
          for (final level in LevelInfo.all)
            OptionCard(
              leading: LevelBadge(code: level.code),
              title: level.name,
              subtitle: level.description,
              selected: draft.level == level.code,
              onTap: () => cubit.setLevel(level.code),
            ),
          OptionCard(
            leading: const IconBox(icon: Icons.bolt_rounded, size: 48),
            title: 'Not sure? Take a quick check',
            subtitle: 'A few questions to estimate your level. Optional.',
            selected: false,
            onTap: () => Navigator.pushNamed(context, Routes.levelCheck),
          ),
        ],
        footer: [
          AppPrimaryButton(
            label: 'Continue',
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.pushNamed(context, Routes.interests),
          ),
        ],
      ),
    );
  }
}
