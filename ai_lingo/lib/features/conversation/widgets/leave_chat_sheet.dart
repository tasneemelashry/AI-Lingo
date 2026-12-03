import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LeaveChatSheet extends StatelessWidget {
  const LeaveChatSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.h,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text('Leave this chat?', style: AppTextStyles.dialogTitle22),
          Text(
            'You’re on turn 3 of 6. We’ll save your words so far, but you won’t get feedback until you finish.',
            style: AppTextStyles.bodyDefault15.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          CustomButton(
            onPressed: () => Navigator.pop(context, false),
            buttonText: 'Keep chatting',
          ),
          CustomButton(
            onPressed: () => Navigator.pop(context, true),
            buttonText: 'Leave chat',
            buttonColor: AppColors.neutralWhite,
            textStyle: AppTextStyles.buttonLabel17.copyWith(
              color: AppColors.statusDanger,
            ),
          ),
        ],
      ),
    );
  }
}
