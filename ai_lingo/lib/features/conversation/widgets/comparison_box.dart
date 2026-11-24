import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// صندوق فيه label صغير + جملة. بيتستخدم مرتين:
/// YOU WROTE (مشطوب) و SOUNDS BETTER.
class ComparisonBox extends StatelessWidget {
  const ComparisonBox({
    super.key,
    required this.label,
    required this.text,
    required this.bg,
    required this.labelColor,
    required this.textColor,
    this.strikeThrough = false,
  });

  final String label;
  final String text;
  final Color bg;
  final Color labelColor;
  final Color textColor;
  final bool strikeThrough;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles().tagOverline11.copyWith(
                  color: labelColor,
                  letterSpacing: 0.6,
                ),
          ),
          SizedBox(height: 4.h),
          Text(
            text,
            style: AppTextStyles(textColor: textColor).labelBold14.copyWith(
                  decoration: strikeThrough ? TextDecoration.lineThrough : null,
                ),
          ),
        ],
      ),
    );
  }
}
