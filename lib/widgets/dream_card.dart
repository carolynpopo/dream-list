import 'package:flutter/material.dart';
import '../models/dream.dart';
import 'progress_bar.dart';

/// 梦想卡片组件
class DreamCard extends StatelessWidget {
  final Dream dream;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  // 配色
  static const Color textColor = Color(0xFF5D4037);
  static const Color secondaryTextColor = Color(0xFF8D6E63);
  static const Color cardColor = Color(0xFFFFF8F0);

  const DreamCard({
    super.key,
    required this.dream,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cardColor,
      elevation: 2,
      shadowColor: Colors.brown.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.brown.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _getCategoryIcon(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      dream.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        decoration: dream.completed
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: secondaryTextColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (dream.completed)
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 24,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red[300],
                      onPressed: onDelete,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DreamProgressBar(
                      percentage: dream.progressPercentage,
                      height: 10,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${dream.currentProgress.toStringAsFixed(dream.currentProgress == dream.currentProgress.roundToDouble() ? 0 : 1)} / ${dream.targetAmount.toStringAsFixed(dream.targetAmount == dream.targetAmount.roundToDouble() ? 0 : 1)} ${dream.unit}',
                style: const TextStyle(
                  fontSize: 14,
                  color: secondaryTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getCategoryIcon() {
    IconData icon;
    Color color;

    switch (dream.category) {
      case DreamCategory.savings:
        icon = Icons.savings;
        color = const Color(0xFF8D6E63); // 棕色
        break;
      case DreamCategory.time:
        icon = Icons.access_time;
        color = const Color(0xFF6D4C41); // 深棕色
        break;
      case DreamCategory.future:
        icon = Icons.auto_awesome;
        color = const Color(0xFFA1887F); // 浅棕色
        break;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
