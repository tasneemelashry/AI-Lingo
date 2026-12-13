import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/action_banner.dart';
import 'package:ai_lingo/core/widgets/custom_bottom_nav_bar.dart';
import 'package:ai_lingo/core/widgets/app_search_field.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/filter_chips.dart';
import 'package:ai_lingo/core/widgets/word_list_card.dart';
import 'package:ai_lingo/core/widgets/word_row.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum WordStatus { newWord, learning, known }

class VocabWord {
  const VocabWord(
    this.word,
    this.meaning,
    this.status, {
    this.partOfSpeech = '',
    this.example = '',
    this.scenarioTitle = '',
    this.savedAt = 0,
  });
  final String word;
  final String meaning;
  final WordStatus status;
  final String partOfSpeech;
  final String example;
  final String scenarioTitle;
  final int savedAt;

  factory VocabWord.fromSaved(SavedWord saved) {
    return VocabWord(
      saved.word,
      saved.definition,
      WordStatus.values[saved.statusIndex],
      partOfSpeech: saved.partOfSpeech,
      example: saved.example,
      scenarioTitle: saved.scenarioTitle,
      savedAt: saved.savedAt,
    );
  }
}

class VocabularyScreen extends StatefulWidget {
  final VoidCallback onReview;
  final VoidCallback onOpenOffline;
  final ValueChanged<VocabWord> onWordTap;
  final ValueChanged<int> onNavTap;
  final List<VocabWord> words;
  final int totalWords;
  final int reviewCount;
  final int offlineWords;
  final int offlineLessons;

  const VocabularyScreen({
    super.key,
    required this.onReview,
    required this.onOpenOffline,
    required this.onWordTap,
    required this.onNavTap,
    this.words = const [],
    this.totalWords = 0,
    this.reviewCount = 0,
    this.offlineWords = 12,
    this.offlineLessons = 3,
  });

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
          fg: AppColors.vocabNewText,
        );
      case WordStatus.learning:
        return const AppTag(
          label: 'Learning',
          bg: AppColors.surfaceBrandTint,
          fg: AppColors.brandPrimary,
        );
      case WordStatus.known:
        return const AppTag(
          label: 'Known',
          bg: AppColors.vocabKnownBg,
          fg: AppColors.vocabKnownText,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = _visible;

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
            16.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'WORDS',
                style: AppTextStyles.tagOverline11
                    .copyWith(color: AppColors.brandPrimary)
                    .copyWith(letterSpacing: 0.8),
              ),
              SizedBox(height: 4.h),
              Text('Your word bank', style: AppTextStyles.headingHeroTitle26),
              SizedBox(height: 4.h),
              Text(
                widget.totalWords == 0
                    ? 'Save words in a chat to build your bank.'
                    : '${widget.totalWords} words so far. Nice collection.',
                style: AppTextStyles.bodySmall13.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 14.h),
              ActionBanner(
                title: '${widget.reviewCount} words ready to review',
                subtitle: widget.reviewCount == 0
                    ? 'Nothing to review yet'
                    : 'About 3 minutes',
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
                      style: AppTextStyles.bodySmall13.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
                    '${widget.offlineWords} words and ${widget.offlineLessons} grammar lessons ready',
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
