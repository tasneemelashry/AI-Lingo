import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    this.hint = 'Search',
    this.controller,
    this.onChanged,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodySmall13.copyWith(
      color: AppColors.textPrimary,
    );
    OutlineInputBorder border() => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: const BorderSide(color: AppColors.borderDefault),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: style,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: AppColors.textPlaceholder),
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 20.sp,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.neutralWhite,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 12.h),
        border: border(),
        enabledBorder: border(),
        focusedBorder: border().copyWith(
          borderSide: const BorderSide(color: AppColors.brandPrimary),
        ),
      ),
    );
  }
}
