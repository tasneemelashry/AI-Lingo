import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/bullet_text.dart';
import 'package:ai_lingo/core/widgets/card_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// كارت 2: What went well.
class WentWellCard extends StatelessWidget {
  const WentWellCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardHeader(
            title: 'What went well',
            icon: Icons.check_rounded,
            iconBg: AppColors.vocabKnownBg,
            iconColor: AppColors.vocabKnownText,
          ),
          SizedBox(height: 12.h),
          for (final item in items) ...[
            BulletText(item),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}
