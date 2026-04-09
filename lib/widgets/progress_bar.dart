import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

/// 线性进度条组件
class DreamProgressBar extends StatelessWidget {
  final double percentage;
  final double height;
  final Color? backgroundColor;
  final Color? progressColor;
  final bool showText;

  const DreamProgressBar({
    super.key,
    required this.percentage,
    this.height = 8,
    this.backgroundColor,
    this.progressColor,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = progressColor ?? _getProgressColor(percentage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: height,
          percent: (percentage / 100).clamp(0.0, 1.0),
          backgroundColor: backgroundColor ?? Colors.brown.withOpacity(0.1),
          progressColor: color,
          barRadius: const Radius.circular(6),
          animation: true,
          animationDuration: 500,
        ),
        if (showText) ...[
          const SizedBox(height: 6),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  // 复古配色：棕色系
  Color _getProgressColor(double percentage) {
    if (percentage >= 100) {
      return const Color(0xFF66BB6A); // 完成绿色
    } else if (percentage >= 70) {
      return const Color(0xFF8D6E63); // 棕色
    } else if (percentage >= 30) {
      return const Color(0xFFA1887F); // 浅棕色
    } else {
      return const Color(0xFFBCAAA4); // 更浅的棕色
    }
  }
}

/// 圆形进度条组件
class DreamCircularProgress extends StatelessWidget {
  final double percentage;
  final double radius;
  final double lineWidth;
  final Color? backgroundColor;
  final Color? progressColor;
  final bool showText;
  final String? centerText;

  const DreamCircularProgress({
    super.key,
    required this.percentage,
    this.radius = 60,
    this.lineWidth = 10,
    this.backgroundColor,
    this.progressColor,
    this.showText = true,
    this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    final color = progressColor ?? _getProgressColor(percentage);

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: lineWidth,
      percent: (percentage / 100).clamp(0.0, 1.0),
      backgroundColor: backgroundColor ?? Colors.brown.withOpacity(0.1),
      progressColor: color,
      circularStrokeCap: CircularStrokeCap.round,
      animation: true,
      animationDuration: 500,
      center: showText
          ? Text(
              centerText ?? '${percentage.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: radius / 3,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            )
          : null,
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage >= 100) {
      return const Color(0xFF66BB6A);
    } else if (percentage >= 70) {
      return const Color(0xFF8D6E63);
    } else if (percentage >= 30) {
      return const Color(0xFFA1887F);
    } else {
      return const Color(0xFFBCAAA4);
    }
  }
}
