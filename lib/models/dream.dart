/// 梦想分类枚举
enum DreamCategory {
  savings, // 存钱
  time,    // 存时间
  future,  // 将来也许
}

extension DreamCategoryExtension on DreamCategory {
  String get displayName {
    switch (this) {
      case DreamCategory.savings:
        return '存钱';
      case DreamCategory.time:
        return '存时间';
      case DreamCategory.future:
        return '将来也许';
    }
  }

  String get value {
    switch (this) {
      case DreamCategory.savings:
        return 'savings';
      case DreamCategory.time:
        return 'time';
      case DreamCategory.future:
        return 'future';
    }
  }

  static DreamCategory fromString(String value) {
    switch (value) {
      case 'savings':
        return DreamCategory.savings;
      case 'time':
        return DreamCategory.time;
      case 'future':
        return DreamCategory.future;
      default:
        return DreamCategory.future;
    }
  }
}

/// 人生金字塔维度
enum PyramidLevel {
  foundation,   // 根基层
  relationship, // 关系层
  growth,       // 成长层
  contribution, // 贡献层
}

extension PyramidLevelExtension on PyramidLevel {
  String get displayName {
    switch (this) {
      case PyramidLevel.foundation:
        return '根基层';
      case PyramidLevel.relationship:
        return '关系层';
      case PyramidLevel.growth:
        return '成长层';
      case PyramidLevel.contribution:
        return '贡献层';
    }
  }

  String get description {
    switch (this) {
      case PyramidLevel.foundation:
        return '健康、财务、安全';
      case PyramidLevel.relationship:
        return '家庭、友情、爱情';
      case PyramidLevel.growth:
        return '技能、知识、心智';
      case PyramidLevel.contribution:
        return '助人、传承、社会影响';
    }
  }

  String get value {
    switch (this) {
      case PyramidLevel.foundation:
        return 'foundation';
      case PyramidLevel.relationship:
        return 'relationship';
      case PyramidLevel.growth:
        return 'growth';
      case PyramidLevel.contribution:
        return 'contribution';
    }
  }

  static PyramidLevel fromString(String value) {
    switch (value) {
      case 'foundation':
        return PyramidLevel.foundation;
      case 'relationship':
        return PyramidLevel.relationship;
      case 'growth':
        return PyramidLevel.growth;
      case 'contribution':
        return PyramidLevel.contribution;
      default:
        return PyramidLevel.foundation;
    }
  }

  int get colorValue {
    switch (this) {
      case PyramidLevel.foundation:
        return 0xFF8D6E63;    // 棕色
      case PyramidLevel.relationship:
        return 0xFFE57373;    // 红色
      case PyramidLevel.growth:
        return 0xFF64B5F6;    // 蓝色
      case PyramidLevel.contribution:
        return 0xFF81C784;    // 绿色
    }
  }
}

/// 梦想模型
class Dream {
  final int? id;
  final String title;
  final DreamCategory category;
  final double targetAmount;
  final double currentProgress;
  final String unit;
  final DateTime createdAt;
  final bool isCompleted;
  // 101梦想清单相关
  final PyramidLevel? pyramidLevel; // 所属金字塔维度
  final bool isPyramid; // 是否属于101梦想清单

  Dream({
    this.id,
    required this.title,
    required this.category,
    required this.targetAmount,
    this.currentProgress = 0,
    required this.unit,
    DateTime? createdAt,
    this.isCompleted = false,
    this.pyramidLevel,
    this.isPyramid = false,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 计算进度百分比 (0-100)
  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    final percentage = (currentProgress / targetAmount) * 100;
    return percentage > 100 ? 100 : percentage;
  }

  /// 是否完成
  bool get completed => currentProgress >= targetAmount;

  /// 从Map创建Dream对象
  factory Dream.fromMap(Map<String, dynamic> map) {
    return Dream(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: DreamCategoryExtension.fromString(map['category'] as String),
      targetAmount: (map['target_amount'] as num).toDouble(),
      currentProgress: (map['current_progress'] as num).toDouble(),
      unit: map['unit'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      isCompleted: (map['is_completed'] as int) == 1,
      pyramidLevel: map['pyramid_level'] != null
          ? PyramidLevelExtension.fromString(map['pyramid_level'] as String)
          : null,
      isPyramid: (map['is_pyramid'] as int?) == 1,
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'category': category.value,
      'target_amount': targetAmount,
      'current_progress': currentProgress,
      'unit': unit,
      'created_at': createdAt.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'pyramid_level': pyramidLevel?.value,
      'is_pyramid': isPyramid ? 1 : 0,
    };
  }

  /// 复制Dream对象
  Dream copyWith({
    int? id,
    String? title,
    DreamCategory? category,
    double? targetAmount,
    double? currentProgress,
    String? unit,
    DateTime? createdAt,
    bool? isCompleted,
    PyramidLevel? pyramidLevel,
    bool? isPyramid,
  }) {
    return Dream(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      targetAmount: targetAmount ?? this.targetAmount,
      currentProgress: currentProgress ?? this.currentProgress,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      pyramidLevel: pyramidLevel ?? this.pyramidLevel,
      isPyramid: isPyramid ?? this.isPyramid,
    );
  }
}
