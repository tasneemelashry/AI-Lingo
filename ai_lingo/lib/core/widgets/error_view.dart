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
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12.h,
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyDefault15.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        CustomButton(onPressed: onRetry, buttonText: 'Try again'),
      ],
    );
  }
}
