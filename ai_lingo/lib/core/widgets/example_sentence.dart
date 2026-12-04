import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// جملة مثال، والكلمة المطلوبة جواها بتتلوّن وعليها highlight.
/// بتدوّر على [highlight] جوه [sentence] (من غير حساسية لحروف كبيرة/صغيرة).
class ExampleSentence extends StatelessWidget {
  const ExampleSentence({
    super.key,
    required this.sentence,
    required this.highlight,
  });

  final String sentence;
  final String highlight;

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.bodySmall13.copyWith(
      color: AppColors.textPrimary,
    );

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
              color: AppColors.brandPrimary,
              fontWeight: FontWeight.w800,
              backgroundColor: AppColors.surfaceBrandTint,
            ),
          ),
          TextSpan(text: sentence.substring(end)),
        ],
      ),
    );
  }
}
