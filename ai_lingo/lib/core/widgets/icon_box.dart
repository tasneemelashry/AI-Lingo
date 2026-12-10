import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IconBox extends StatelessWidget {
  const IconBox({
    super.key,
    required this.icon,
    this.size = 56,
    this.backgroundColor = AppColors.surfaceBrandTint,
  });

  final IconData icon;
  final double size;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Icon(icon, size: (size * 0.45).w, color: AppColors.brandPrimary),
    );
  }
}
