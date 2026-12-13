import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WordListCard extends StatelessWidget {
  const WordListCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(
                height: 20.h,
                thickness: 1,
                color: AppColors.borderDefault,
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}
