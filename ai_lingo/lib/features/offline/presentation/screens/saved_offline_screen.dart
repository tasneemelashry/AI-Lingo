
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/action_banner.dart';
import 'package:ai_lingo/core/widgets/app_bottom_nav.dart';
import 'package:ai_lingo/core/widgets/app_segmented_tabs.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/section_title.dart';
import 'package:ai_lingo/core/widgets/word_list_card.dart';
import 'package:ai_lingo/core/widgets/word_row.dart';
import 'package:ai_lingo/features/offline/widgets/lesson_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';



class OfflineWord {
  const OfflineWord(this.word, this.meaning, {this.syncing = false});
  final String word;
  final String meaning;
  final bool syncing;
}

class OfflineLesson {
  const OfflineLesson(this.title, this.subtitle, {this.icon});
  final String title;
  final String subtitle;
  final IconData? icon;
}

const _demoWords = [
  OfflineWord('latte', 'A coffee made with hot milk'),
  OfflineWord('I’d like…', 'A polite way to order or ask'),
  OfflineWord('reservation', 'A booking for a room or table'),
  OfflineWord('itinerary', 'A plan for a trip'),
  OfflineWord('decaf', 'Coffee without much caffeine', syncing: true),
];

const _demoLessons = [
  OfflineLesson('Ordering at a café', 'Chat, feedback and 2 words',
      icon: Icons.coffee_outlined),
  OfflineLesson('Checking in at a hotel', 'Chat, feedback and 4 words',
      icon: Icons.hotel_outlined),
  OfflineLesson('Introducing yourself at work', 'Chat, feedback and 3 words',
      icon: Icons.work_outline_rounded),
];

class SavedOfflineScreen extends StatefulWidget {
  const SavedOfflineScreen({
    super.key,
    required this.onBack,
    required this.onNavTap,
    this.onWordTap,
    this.onLessonTap,
    this.words = _demoWords,
    this.lessons = _demoLessons,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: AppBottomNav(currentIndex: 2, onTap: widget.onNavTap),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18.w, 8.h, 18.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleIconButton(
                   icon: Icons.arrow_back_ios_new_rounded,
                  onTap: widget.onBack, // استدعاء وظيفة الرجوع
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
                  'Lessons · ${widget.lessons.length}',
                ],
                selectedIndex: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
              SizedBox(height: 12.h),
              WordListCard(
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
              ),
              SizedBox(height: 16.h),
              const SectionTitle('Saved lessons'),
              SizedBox(height: 8.h),
              for (final l in widget.lessons) ...[
                LessonRow(
                  title: l.title,
                  subtitle: l.subtitle,
                  icon: l.icon ?? Icons.chat_bubble_outline_rounded,
                  onTap: widget.onLessonTap == null
                      ? null
                      : () => widget.onLessonTap!(l),
                  trailing: const AppTag(
                    label: 'Offline',
                    bg: AppColors.vocabKnownBg,
                    fg: AppColors.vocabKnownText,
                  ),
                ),
                SizedBox(height: 8.h),
              ],
            ],
          ),
        ),
      ),
    );
  }
}