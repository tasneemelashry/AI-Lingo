import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/features/conversation/widgets/highlighted_word.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.text,
    this.isUser = false,
    this.knownWords = const [],
    this.newWords = const [],
    this.onWordTap,
  });

  final String text;
  final bool isUser;
  final List<String> knownWords;
  final List<String> newWords;
  final void Function(String word)? onWordTap;

  List<InlineSpan> buildSpans() {
    final terms = [...newWords, ...knownWords].where((w) => w.isNotEmpty);
    if (isUser || terms.isEmpty) return [TextSpan(text: text)];

    final pattern = RegExp(
      '\\b(${terms.map(RegExp.escape).join('|')})\\b',
      caseSensitive: false,
    );
    final spans = <InlineSpan>[];
    int start = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final word = match.group(0)!;
      final isNew = newWords.any((w) => w.toLowerCase() == word.toLowerCase());
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: HighlightedWord(
            word: word,
            isNew: isNew,
            onTap: () => onWordTap?.call(word),
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: 270.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: isUser ? AppColors.brandPrimary : AppColors.neutralWhite,
        borderRadius: BorderRadius.circular(18.r),
        border: isUser ? null : Border.all(color: AppColors.borderDefault),
      ),
      child: Text.rich(
        TextSpan(
          children: buildSpans(),
          style: AppTextStyles.bodyDefault15.copyWith(
            color: isUser ? AppColors.neutralWhite : AppColors.textPrimary,
          ),
        ),
      ),
    );

    if (isUser) {
      return Align(alignment: Alignment.centerRight, child: bubble);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8.w,
      children: [
        Image.asset(AppAssets.appLogo, width: 30.w),
        bubble,
      ],
    );
  }
}
