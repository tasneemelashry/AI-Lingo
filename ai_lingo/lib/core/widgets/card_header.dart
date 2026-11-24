import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// هيدر الكارت: أيقونة داخل دايرة + عنوان + widget اختياري على اليمين (تاج مثلاً).
class CardHeader extends StatelessWidget {
  const CardHeader({
    super.key,
    required this.title,
    this.icon,
    this.iconBg = AppColors.surfaceBrandTint,
    this.iconColor = AppColors.brandPrimary,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Color iconBg;
  final Color iconColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 16.sp, color: iconColor),
          ),
          SizedBox(width: 10.w),
        ],
        Expanded(child: Text(title, style: AppTextStyles().labelStrong13)),
        if (trailing != null) trailing!,
      ],
    );
  }
}
