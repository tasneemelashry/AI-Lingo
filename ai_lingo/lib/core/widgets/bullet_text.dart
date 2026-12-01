import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Text with a colored bullet at the beginning.
class BulletText extends StatelessWidget {
  const BulletText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodySmall13;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '•  ',
            style: style.copyWith(color: AppColors.vocabKnownAccent),
          ),
          TextSpan(text: text),
        ],
      ),
      style: style,
    );
  }
}
