
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/action_banner.dart';
import 'package:ai_lingo/core/widgets/app_bottom_nav.dart';
import 'package:ai_lingo/core/widgets/app_search_field.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/filter_chips.dart';
import 'package:ai_lingo/core/widgets/word_list_card.dart';
import 'package:ai_lingo/core/widgets/word_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum WordStatus { newWord, learning, known }

class VocabWord {
  const VocabWord(this.word, this.meaning, this.status);
  final String word;
  final String meaning;
  final WordStatus status;
}

const _demoWords = [
  VocabWord('latte', 'A coffee made with hot milk', WordStatus.newWord),
  VocabWord('decaf', 'Coffee without much caffeine', WordStatus.newWord),
  VocabWord('reservation', 'A booking for a room or table', WordStatus.learning),
  VocabWord('itinerary', 'A plan for a trip', WordStatus.learning),
  VocabWord('recommend', 'To suggest something good', WordStatus.known),
  VocabWord('available', 'Ready to use or buy', WordStatus.known),
  VocabWord('schedule', 'A plan of times and events', WordStatus.known),
];

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({
    super.key,
    required this.onReview,
    required this.onOpenOffline,
    required this.onWordTap,
    required this.onNavTap,
    this.words = _demoWords,
    this.totalWords = 42,
    this.reviewCount = 8,
    this.offlineWords = 12,
    this.offlineLessons = 3,
  });

  final VoidCallback onReview;
  final VoidCallback onOpenOffline;
  final ValueChanged<VocabWord> onWordTap;
  final ValueChanged<int> onNavTap;
  final List<VocabWord> words;
  final int totalWords;
  final int reviewCount;
  final int offlineWords;
  final int offlineLessons;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  static const _filters = ['All', 'New', 'Learning', 'Known'];
  int _filter = 0;
  String _query = '';

  List<VocabWord> get _visible {
    return widget.words.where((w) {
      final okFilter = _filter == 0 || w.status.index == _filter - 1;
      final okQuery =
          _query.isEmpty || w.word.toLowerCase().contains(_query.toLowerCase());
      return okFilter && okQuery;
    }).toList();
  }

  Widget _tag(WordStatus s) {
    switch (s) {
      case WordStatus.newWord:
        return const AppTag(
            label: 'New',
            bg: AppColors.vocabNewBg,
            fg: AppColors.vocabNewText);
      case WordStatus.learning:
        return const AppTag(
            label: 'Learning',
            bg: AppColors.surfaceBrandTint,
            fg: AppColors.brandPrimary);
      case WordStatus.known:
        return const AppTag(
            label: 'Known',
            bg: AppColors.vocabKnownBg,
            fg: AppColors.vocabKnownText);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = _visible;

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      bottomNavigationBar: AppBottomNav(currentIndex: 2, onTap: widget.onNavTap),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'WORDS',
                style: AppTextStyles.tagOverline11.copyWith(color: AppColors.brandPrimary)
                    .copyWith(letterSpacing: 0.8),
              ),
              SizedBox(height: 4.h),
              Text(
                'Your word bank',
                style: AppTextStyles.headingHeroTitle26,
              ),
              SizedBox(height: 4.h),
              Text(
                '${widget.totalWords} words so far. Nice collection.',
                style: AppTextStyles.bodySmall13.copyWith(color: AppColors.textSecondary),
              ),
              SizedBox(height: 14.h),
              ActionBanner(
                title: '${widget.reviewCount} words ready to review',
                subtitle: 'About 3 minutes',
                iconAsset: AppAssets.bookIcon,
                bg: AppColors.brandPrimary,
                titleColor: AppColors.neutralWhite,
                subtitleColor: AppColors.textOnPrimaryMuted,
                iconBg: AppColors.badgeGold,
                iconColor: AppColors.textPrimary,
                onTap: widget.onReview,
              ),
              SizedBox(height: 12.h),
              AppSearchField(
                hint: 'Search your words',
                onChanged: (v) => setState(() => _query = v),
              ),
              SizedBox(height: 12.h),
              FilterChips(
                labels: _filters,
                selectedIndex: _filter,
                onChanged: (i) => setState(() => _filter = i),
              ),
              SizedBox(height: 12.h),
              if (words.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Center(
                    child: Text(
                      'No words found',
                      style: AppTextStyles.bodySmall13.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                WordListCard(
                  rows: [
                    for (final w in words)
                      InkWell(
                        onTap: () => widget.onWordTap(w),
                        child: WordRow(
                          word: w.word,
                          meaning: w.meaning,
                          trailing: _tag(w.status),
                        ),
                      ),
                  ],
                ),
              SizedBox(height: 12.h),
              ActionBanner(
                title: 'Saved for offline',
                subtitle:
                    '${widget.offlineWords} words and ${widget.offlineLessons} lessons ready',
                iconAsset: AppAssets.downloadIcon,
                bg: AppColors.vocabKnownBg,
                titleColor: AppColors.vocabKnownTextStrong,
                subtitleColor: AppColors.vocabKnownTextBody,
                iconBg: AppColors.neutralWhite,
                iconColor: AppColors.vocabKnownAccent,
                onTap: widget.onOpenOffline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}