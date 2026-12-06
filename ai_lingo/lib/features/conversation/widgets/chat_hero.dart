import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatHero extends StatelessWidget {
  const ChatHero({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Container(
        height: 250.h,
        width: double.infinity,
        color: AppColors.surfaceBrandTint,
        child: Image.asset(AppAssets.conversationComplete, fit: BoxFit.cover),
      ),
    );
  }
}
