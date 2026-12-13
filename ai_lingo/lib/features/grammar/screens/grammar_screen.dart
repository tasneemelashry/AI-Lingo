import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/filter_chips.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GrammarScreen extends StatefulWidget {
  const GrammarScreen({super.key});

  @override
  State<GrammarScreen> createState() => _GrammarScreenState();
}

class _GrammarScreenState extends State<GrammarScreen> {
  late int levelIndex;

  @override
  void initState() {
    super.initState();
    final level = context.read<LearningCubit>().state.profile.level;
    final index = GrammarTopic.levels.indexOf(level);
    levelIndex = index < 0 ? 1 : index;
  }

  Widget statusTag(int? percent) {
    if (percent == null) {
      return const AppTag(
        label: 'New',
        bg: AppColors.vocabNewBg,
        fg: AppColors.vocabNewText,
      );
    }
    if (percent >= 80) {
      return AppTag(
        label: 'Mastered $percent%',
        bg: AppColors.vocabKnownBg,
        fg: AppColors.vocabKnownText,
      );
    }
    return AppTag(
      label: 'Practiced $percent%',
      bg: AppColors.surfaceBrandTint,
      fg: AppColors.brandPrimary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final LearningState learning = context.watch<LearningCubit>().state;
    final level = GrammarTopic.levels[levelIndex];
    final topics = GrammarTopic.forLevel(level);
    final done = topics
        .where((t) => (learning.grammar[t.id] ?? 0) >= 80)
        .length;
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            8.h,
            AppSpacing.screenH,
            24.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14.h,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  iconSize: 14,
                  tooltip: 'Back',
                  onTap: () => Navigator.pop(context),
                ),
              ),
              Text(
                'GRAMMAR',
                style: AppTextStyles.tagOverline11.copyWith(
                  color: AppColors.brandPrimary,
                ),
              ),
              Text(
                'Rules that make you sound natural',
                style: AppTextStyles.headingScreenTitle26,
              ),
              Text(
                'Short lessons for every level, with examples and practice. $done of ${topics.length} mastered at $level.',
                style: AppTextStyles.bodySmall13.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              FilterChips(
                labels: GrammarTopic.levels,
                selectedIndex: levelIndex,
                onChanged: (i) => setState(() => levelIndex = i),
              ),
              for (final topic in topics)
                Material(
                  color: AppColors.neutralWhite,
                  borderRadius: BorderRadius.circular(18.r),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18.r),
                    onTap: () => Navigator.pushNamed(
                      context,
                      Routes.grammarLesson,
                      arguments: topic,
                    ),
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 3.h,
                              children: [
                                Text(
                                  topic.title,
                                  style: AppTextStyles.labelStrong15,
                                ),
                                Text(
                                  topic.summary,
                                  style: AppTextStyles.captionRegular12
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          statusTag(learning.grammar[topic.id]),
                        ],
                      ),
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
