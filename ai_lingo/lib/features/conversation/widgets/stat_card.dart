import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت إحصائية (رقم + label).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String value;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles(textColor: fg);
    return Container(
  alignment: Alignment.center,
  padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 6.w),
  decoration: BoxDecoration(
    color: bg,
    borderRadius: BorderRadius.circular(16.r),
  ),
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(value, style: style.statNumberLg26),
      SizedBox(height: 2.h),
      Text(
        label,
        textAlign: TextAlign.center,
        style: style.captionRegular12,
      ),
    ],
  ),
);
  }
}