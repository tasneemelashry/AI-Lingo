
import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
 
/// الزرار الأساسي (CTA). مكرر
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  });
 
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;
 
  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles(textColor: AppColors.neutralWhite);
    return SizedBox(
      height: 54.h,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: style.buttonLabel17),
            if (trailingIcon != null) ...[
              SizedBox(width: 8.w),
              Icon(trailingIcon, size: 20.sp, color: AppColors.neutralWhite),
            ],
          ],
        ),
      ),
    );
  }
}