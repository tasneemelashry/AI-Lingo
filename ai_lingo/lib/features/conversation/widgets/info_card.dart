import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت عام (أيقونة + eyebrow + عنوان + وصف) للـ Badge و Up next.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.leading,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.bg,
    required this.eyebrowColor,
    required this.titleColor,
    required this.subtitleColor,
  });

  final Widget leading;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Color bg;
  final Color eyebrowColor;
  final Color titleColor;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          leading,
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: AppTextStyles.tagOverline11.copyWith(
                    color: eyebrowColor,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  title,
                  style: AppTextStyles.labelStrong15.copyWith(
                    color: titleColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: AppTextStyles.captionRegular12.copyWith(
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
