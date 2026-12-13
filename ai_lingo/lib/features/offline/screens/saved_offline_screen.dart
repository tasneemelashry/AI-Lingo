import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/action_banner.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/app_segmented_tabs.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/section_title.dart';
import 'package:ai_lingo/core/widgets/word_list_card.dart';
import 'package:ai_lingo/core/widgets/word_row.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:ai_lingo/features/offline/widgets/lesson_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OfflineWord {
  final String word;
  final String meaning;
  final bool syncing;

  const OfflineWord(this.word, this.meaning, {this.syncing = false});
}

class OfflineLesson {
  final String title;
  final String subtitle;
  final IconData? icon;
  final GrammarTopic? topic;

  const OfflineLesson(this.title, this.subtitle, {this.icon, this.topic});
}

class SavedOfflineScreen extends StatefulWidget {
  const SavedOfflineScreen({
    super.key,
    required this.onBack,
    required this.onNavTap,
    this.onWordTap,
    this.onLessonTap,
    this.words = const [],
    this.lessons = const [],
  });

  final VoidCallback onBack;
  final ValueChanged<int> onNavTap;
  final ValueChanged<OfflineWord>? onWordTap;
  final ValueChanged<OfflineLesson>? onLessonTap;
  final List<OfflineWord> words;
  final List<OfflineLesson> lessons;

  @override
  State<SavedOfflineScreen> createState() => _SavedOfflineScreenState();
}

class _SavedOfflineScreenState extends State<SavedOfflineScreen> {
  int _tab = 0;

  Widget _wordTag(OfflineWord w) {
    if (w.syncing) {
      return const AppTag(
        label: 'Syncing',
        bg: AppColors.surfaceBrandTint,
        fg: AppColors.brandPrimary,
      );
    }
    return const AppTag(
      label: 'Offline',
      bg: AppColors.vocabKnownBg,
      fg: AppColors.vocabKnownText,
      icon: Icons.check_rounded,
    );
  }

  Widget _empty(String message) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall13.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTap: widget.onNavTap,
      ),
      body: SafeArea(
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
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: widget.onBack,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Saved',
                    style: AppTextStyles.labelBold14.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 18.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              ActionBanner(
                title: 'Ready without internet',
                subtitle:
                    'Review saved items anywhere. New AI chats need a connection.',
                iconAsset: AppAssets.downloadIcon,
                bg: AppColors.vocabKnownBg,
                titleColor: AppColors.vocabKnownTextStrong,
                subtitleColor: AppColors.vocabKnownTextBody,
                iconBg: AppColors.neutralWhite,
                iconColor: AppColors.vocabKnownAccent,
                showArrow: false,
              ),
              SizedBox(height: 12.h),
              AppSegmentedTabs(
                labels: [
                  'Words · ${widget.words.length}',
                  'Grammar · ${widget.lessons.length}',
                ],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              SizedBox(height: 12.h),
              if (_tab == 0)
                widget.words.isEmpty
                    ? _empty('Words you save in chats will be ready offline.')
                    : WordListCard(
                        rows: [
                          for (final w in widget.words)
                            InkWell(
                              onTap: widget.onWordTap == null
                                  ? null
                                  : () => widget.onWordTap!(w),
                              child: WordRow(
                                word: w.word,
                                meaning: w.meaning,
                                trailing: _wordTag(w),
                              ),
                            ),
                        ],
                      )
              else if (widget.lessons.isEmpty)
                _empty('Grammar lessons you open will be ready offline.')
              else ...[
                const SectionTitle('Saved grammar'),
                SizedBox(height: 8.h),
                for (final lesson in widget.lessons) ...[
                  LessonRow(
                    title: lesson.title,
                    subtitle: lesson.subtitle,
                    icon: lesson.icon ?? Icons.chat_bubble_outline_rounded,
                    onTap: widget.onLessonTap == null
                        ? null
                        : () => widget.onLessonTap!(lesson),
                    trailing: const AppTag(
                      label: 'Offline',
                      bg: AppColors.vocabKnownBg,
                      fg: AppColors.vocabKnownText,
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
