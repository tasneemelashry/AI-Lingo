import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// زرار بحدود. الألوان قابلة للتغيير:
/// - Save "I'd like..."  → الافتراضي (حدود وكلام بنفسجي)
/// - Practice more       → bg أبيض + borderColor فاتح + textColor غامق
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.borderColor = AppColors.brandPrimary,
    this.textColor = AppColors.brandPrimary,
    this.bg = Colors.transparent,
    this.height = 44,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color borderColor;
  final Color textColor;
  final Color bg;
  final double height;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles(textColor: textColor);
    return SizedBox(
      height: height.h,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16.sp, color: textColor),
              SizedBox(width: 6.w),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: style.labelBold14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
