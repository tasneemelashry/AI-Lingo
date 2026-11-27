import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.onPressed,
    required this.buttonText,
    this.buttonIcon,
    this.buttonColor = AppColors.brandPrimary,
    this.textStyle,
    this.buttonWidth = 360,
    this.isLoading = false,
  });

  final void Function()? onPressed;
  final Color buttonColor;
  final String buttonText;
  final TextStyle? textStyle;
  final String? buttonIcon;
  final double buttonWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        disabledBackgroundColor: buttonColor.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(15),
        ),
        fixedSize: Size(buttonWidth.w, 56.h),
      ),
      child: isLoading
          ? SizedBox(
              width: 24.w,
              height: 24.h,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.neutralWhite,
              ),
            )
          : Row(
              spacing: 10.h,
              mainAxisSize: .min,
              children: [
                Text(
                  buttonText,
                  style:
                      textStyle ??
                      AppTextStyles.buttonLabel17.copyWith(
                        color: AppColors.neutralWhite,
                      ),
                ),
                if (buttonIcon != null)
                  Image.asset(
                    buttonIcon!,
                    width: 25.w,
                    color: AppColors.neutralWhite,
                  ),
              ],
            ),
    );
  }
}
