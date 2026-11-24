import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// زرار مربع بحواف دايرية (إغلاق / رجوع / أي أيقونة).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.bg = AppColors.surfaceBrandTint,
    this.iconColor = AppColors.textPrimary,
    this.size = 40,
    this.iconSize = 16,
    this.radius = 12,
    this.alignment,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color bg;
  final Color iconColor;
  final double size;
  final double iconSize;

  /// درجة استدارة الحواف. كل ما زادت الشكل يقرّب من الدايرة.
  final double radius;

  /// مكان الزرار (Alignment.centerRight مثلاً). لو null بيفضل في مكانه الطبيعي.
  final AlignmentGeometry? alignment;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius.r);

    Widget button = Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: bg,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: SizedBox(
            width: size.r,
            height: size.r,
            child: Icon(icon, size: iconSize.sp, color: iconColor),
          ),
        ),
      ),
    );

    if (alignment != null) {
      button = Align(alignment: alignment!, child: button);
    }
    return button;
  }
}