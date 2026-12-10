import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final void Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      message,
      textAlign: TextAlign.center,
      style: AppTextStyles.bodyDefault15.copyWith(
        color: AppColors.textSecondary,
      ),
    );
    final button = CustomButton(onPressed: onRetry, buttonText: 'Try again');
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12.h,
            children: [text, button],
          );
        }
        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.screenH,
            16.h,
            AppSpacing.screenH,
            16.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12.h,
                      children: [
                        Icon(
                          Icons.wifi_off_rounded,
                          size: 40.sp,
                          color: AppColors.brandPrimaryDark,
                        ),
                        text,
                      ],
                    ),
                  ),
                ),
              ),
              button,
            ],
          ),
        );
      },
    );
  }
}
