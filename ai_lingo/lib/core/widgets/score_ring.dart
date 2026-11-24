import 'dart:math' as math;

import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// حلقة تقدّم دائرية بيتكتب في نصها "score/total" (مثلاً 4/5).
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    required this.total,
    this.size = 80,
  });

  final int score;
  final int total;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles(textColor: AppColors.neutralWhite);
    return SizedBox(
      width: size.r,
      height: size.r,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score / total),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, value, __) => CustomPaint(
          painter: _RingPainter(progress: value, stroke: 6.r),
          child: Center(
            child: Text('$score/$total', style: style.labelStrong15),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.stroke});

  final double progress;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppColors.neutralWhite.withValues(alpha: 0.25);
    canvas.drawArc(arcRect, 0, math.pi * 2, false, track);

    final bar = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = AppColors.badgeGold;
    canvas.drawArc(arcRect, -math.pi / 2, math.pi * 2 * progress, false, bar);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}
