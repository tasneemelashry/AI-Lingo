

import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_buttons.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/card_header.dart';
import 'package:ai_lingo/core/widgets/circle_icon_button.dart';
import 'package:ai_lingo/core/widgets/example_sentence.dart';
import 'package:ai_lingo/core/widgets/nav_row.dart';
import 'package:ai_lingo/features/vocabulary/widgets/switch_row.dart';
import 'package:ai_lingo/features/vocabulary/widgets/word_chip.dart';
import 'package:ai_lingo/features/vocabulary/widgets/word_hero_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.onBack,
    required this.onUseInChat,
    required this.onOpenLesson,
    this.onOfflineChanged,
    this.word = 'latte',
    this.partOfSpeech = 'noun',
    this.meaning = 'A coffee made with hot milk.',
    this.examples = const [
      'I’d like a hot latte, please.',
      'Can I get an iced latte?',
    ],
    this.foundInTitle = 'Ordering at a café',
    this.foundInSubtitle = 'Today · Daily life',
    this.nearbyWords = const ['coffee', 'milk', 'recommend', 'available'],
    this.nearbyNote =
        'Your next chat will mix these in so “latte” has company.',
    this.availableOffline = true,
  });

  final VoidCallback onBack;
  final VoidCallback onUseInChat;
  final VoidCallback onOpenLesson;
  final ValueChanged<bool>? onOfflineChanged;
  final String word;
  final String partOfSpeech;
  final String meaning;
  final List<String> examples;
  final String foundInTitle;
  final String foundInSubtitle;
  final List<String> nearbyWords;
  final String nearbyNote;
  final bool availableOffline;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  late bool _offline = widget.availableOffline;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(AppSpacing.screenH, 8.h, AppSpacing.screenH, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    iconSize: 14,
                    tooltip: 'Back',
                    onTap: widget.onBack,
                  ),
                  Expanded(
                    child: Text(
                      'WORD DETAIL',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.tagOverline11.copyWith(
                        color: AppColors.brandPrimary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  SizedBox(width: 34.r),
                ],
              ),
              SizedBox(height: 14.h),

              WordHeroCard(
                word: widget.word,
                partOfSpeech: widget.partOfSpeech,
                meaning: widget.meaning,
              ),
              SizedBox(height: 12.h),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardHeader(title: 'How people say it'),
                    SizedBox(height: 10.h),
                    for (final e in widget.examples) ...[
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardTint,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: ExampleSentence(
                          sentence: e,
                          highlight: widget.word,
                          highlightColor: AppColors.vocabNewText,
                          highlightBg: AppColors.vocabNewBg,
                        ),
                      ),
                      SizedBox(height: 8.h),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardHeader(title: 'Found in'),
                    SizedBox(height: 10.h),
                    NavRow(
                      icon: Icons.local_cafe_outlined,
                      title: widget.foundInTitle,
                      subtitle: widget.foundInSubtitle,
                      onTap: widget.onOpenLesson,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardHeader(title: 'Words you know nearby'),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final w in widget.nearbyWords)
                          WordChip(label: w),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      widget.nearbyNote,
                      style: AppTextStyles.captionRegular12.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              AppCard(
                child: SwitchRow(
                  title: 'Available offline',
                  subtitle: 'Keep this word on your phone',
                  value: _offline,
                  onChanged: (v) {
                    setState(() => _offline = v);
                    widget.onOfflineChanged?.call(v);
                  },
                ),
              ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.screenH, 0, AppSpacing.screenH, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              SizedBox(height: 16.h),

              AppPrimaryButton(
                label: 'Use it in a chat',
                trailingIcon: Icons.arrow_forward_rounded,
                onPressed: widget.onUseInChat,
              ),
                ],
              ),
            ),
            ],
        ),
      ),
    );
  }
}
