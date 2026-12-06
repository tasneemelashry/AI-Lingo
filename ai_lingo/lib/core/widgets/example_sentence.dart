
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// جملة مثال، والكلمة المطلوبة جواها بتتلوّن وعليها highlight.
class ExampleSentence extends StatelessWidget {
  const ExampleSentence({
    super.key,
    required this.sentence,
    required this.highlight,
    this.highlightColor = AppColors.brandPrimary,
    this.highlightBg = AppColors.surfaceBrandTint,
  });

  final String sentence;
  final String highlight;
  final Color highlightColor;
  final Color highlightBg;

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.bodySmall13;
    final start = sentence.toLowerCase().indexOf(highlight.toLowerCase());

    if (start == -1 || highlight.isEmpty) {
      return Text(sentence, style: base);
    }

    final end = start + highlight.length;

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: sentence.substring(0, start)),
          TextSpan(
            text: sentence.substring(start, end),
            style: base.copyWith(
              color: highlightColor,
              fontWeight: FontWeight.w800,
              backgroundColor: highlightBg,
            ),
          ),
          TextSpan(text: sentence.substring(end)),
        ],
      ),
    );
  }
}
