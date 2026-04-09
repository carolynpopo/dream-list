/// 进度记录模型
class ProgressRecord {
  final int? id;
  final int dreamId;
  final double recordValue;
  final String note;
  final DateTime createdAt;

  ProgressRecord({
    this.id,
    required this.dreamId,
    required this.recordValue,
    this.note = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 从Map创建ProgressRecord对象
  factory ProgressRecord.fromMap(Map<String, dynamic> map) {
    return ProgressRecord(
      id: map['id'] as int?,
      dreamId: map['dream_id'] as int,
      recordValue: (map['record_value'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'dream_id': dreamId,
      'record_value': recordValue,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制ProgressRecord对象
  ProgressRecord copyWith({
    int? id,
    int? dreamId,
    double? recordValue,
    String? note,
    DateTime? createdAt,
  }) {
    return ProgressRecord(
      id: id ?? this.id,
      dreamId: dreamId ?? this.dreamId,
      recordValue: recordValue ?? this.recordValue,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
