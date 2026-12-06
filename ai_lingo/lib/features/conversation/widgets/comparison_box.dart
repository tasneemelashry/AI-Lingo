import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// صندوق مقارنة بين الجملة الأصلية والصياغة الأفضل.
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
            style: AppTextStyles.tagOverline11.copyWith(
              color: labelColor,
              letterSpacing: 0.6,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            text,
            style: AppTextStyles.labelBold14.copyWith(
              color: textColor,
              decoration: strikeThrough
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
