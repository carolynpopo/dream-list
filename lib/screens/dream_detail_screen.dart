import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/dream.dart';
import '../models/progress_record.dart';
import '../database/database_helper.dart';
import '../widgets/progress_bar.dart';
import 'add_dream_screen.dart';
import 'pomodoro_timer_screen.dart';

/// 梦想详情屏幕
class DreamDetailScreen extends StatefulWidget {
  final Dream dream;

  const DreamDetailScreen({super.key, required this.dream});

  @override
  State<DreamDetailScreen> createState() => _DreamDetailScreenState();
}

class _DreamDetailScreenState extends State<DreamDetailScreen> {
  late Dream _dream;
  List<ProgressRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _dream = widget.dream;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    final dream = await DatabaseHelper.instance.getDream(_dream.id!);
    final records = await DatabaseHelper.instance.getProgressRecords(_dream.id!);

    setState(() {
      _dream = dream ?? _dream;
      _records = records;
      _isLoading = false;
    });
  }

  Future<void> _addProgress() async {
    final valueController = TextEditingController();
    final noteController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('记录进度'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: valueController,
              decoration: InputDecoration(
                labelText: '本次进度',
                hintText: '例如：100',
                suffixText: _dream.unit,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: '备注（可选）',
                hintText: '例如：看了《书名》',
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (result == true) {
      final value = double.tryParse(valueController.text);
      if (value == null || value <= 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('请输入有效的正数')),
          );
        }
        return;
      }

      final record = ProgressRecord(
        dreamId: _dream.id!,
        recordValue: value,
        note: noteController.text.trim(),
      );

      await DatabaseHelper.instance.insertProgressRecord(record);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('梦想详情'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddDreamScreen(dream: _dream),
                ),
              );
              if (result == true) {
                _loadData();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildContent(),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 番茄钟按钮（仅"存时间"类别显示）
          if (_dream.category == DreamCategory.time)
            FloatingActionButton(
              heroTag: 'pomodoro',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PomodoroTimerScreen(dream: _dream),
                  ),
                ).then((_) => _loadData());
              },
              backgroundColor: const Color(0xFFC8943A),
              child: const Icon(Icons.timer, color: Colors.white),
            ),
          const SizedBox(height: 12),
          // 记录进度按钮
          FloatingActionButton.extended(
            heroTag: 'progress',
            onPressed: _addProgress,
            icon: const Icon(Icons.add),
            label: const Text('记录进度'),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 梦想信息卡片
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // 圆形进度条
                  Center(
                    child: DreamCircularProgress(
                      percentage: _dream.progressPercentage,
                      radius: 80,
                      lineWidth: 12,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 梦想标题
                  Text(
                    _dream.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // 分类标签
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _dream.category.displayName,
                      style: TextStyle(
                        color: _getCategoryColor(),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 进度文字
                  Text(
                    '${_dream.currentProgress.toStringAsFixed(_dream.currentProgress == _dream.currentProgress.roundToDouble() ? 0 : 1)} / ${_dream.targetAmount.toStringAsFixed(_dream.targetAmount == _dream.targetAmount.roundToDouble() ? 0 : 1)} ${_dream.unit}',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (_dream.completed) ...[
                    const SizedBox(height: 12),
                    Chip(
                      avatar: const Icon(Icons.check_circle, color: Colors.green),
                      label: const Text(
                        '已完成！',
                        style: TextStyle(color: Colors.green),
                      ),
                      backgroundColor: Colors.green.withOpacity(0.1),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 进度记录列表
          const Text(
            '进度记录',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          if (_records.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey[300]),
                    const SizedBox(height: 8),
                    Text(
                      '暂无记录',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _records.length,
              itemBuilder: (context, index) {
                final record = _records[index];
                return _buildRecordItem(record);
              },
            ),
          const SizedBox(height: 80), // 为FAB留出空间
        ],
      ),
    );
  }

  Widget _buildRecordItem(ProgressRecord record) {
    final dateFormat = DateFormat('MM/dd HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          child: const Icon(Icons.add, color: Colors.green),
        ),
        title: Text(
          '+${record.recordValue.toStringAsFixed(record.recordValue == record.recordValue.roundToDouble() ? 0 : 1)} ${_dream.unit}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (record.note.isNotEmpty) Text(record.note),
            Text(
              dateFormat.format(record.createdAt),
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: Colors.red[300]),
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('确认删除'),
                content: const Text('确定要删除这条记录吗？'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('取消'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('删除'),
                  ),
                ],
              ),
            );

            if (confirmed == true) {
              // 删除记录并减少进度
              final newProgress = _dream.currentProgress - record.recordValue;
              await DatabaseHelper.instance.updateDreamProgress(
                _dream.id!,
                newProgress < 0 ? 0 : newProgress,
              );
              await DatabaseHelper.instance.deleteProgressRecord(record.id!);
              _loadData();
            }
          },
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (_dream.category) {
      case DreamCategory.savings:
        return Colors.green;
      case DreamCategory.time:
        return Colors.blue;
      case DreamCategory.future:
        return Colors.purple;
    }
  }
}
