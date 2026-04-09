import 'package:flutter/material.dart';
import '../models/dream.dart';
import '../database/database_helper.dart';
import '../widgets/dream_card.dart';
import 'dream_detail_screen.dart';

/// 梦想列表屏幕
class DreamListScreen extends StatefulWidget {
  final DreamCategory category;
  final VoidCallback? onRefresh;

  const DreamListScreen({
    super.key,
    required this.category,
    this.onRefresh,
  });

  @override
  State<DreamListScreen> createState() => _DreamListScreenState();
}

class _DreamListScreenState extends State<DreamListScreen> {
  List<Dream> _dreams = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDreams();
  }

  @override
  void didUpdateWidget(DreamListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category) {
      _loadDreams();
    }
  }

  Future<void> _loadDreams() async {
    setState(() {
      _isLoading = true;
    });

    final dreams = await DatabaseHelper.instance.getDreamsByCategory(widget.category);

    setState(() {
      _dreams = dreams;
      _isLoading = false;
    });
  }

  Future<void> _deleteDream(Dream dream) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除"${dream.title}"吗？'),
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

    if (confirmed == true && dream.id != null) {
      await DatabaseHelper.instance.deleteDream(dream.id!);
      _loadDreams();
      widget.onRefresh?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_dreams.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadDreams,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 100),
        itemCount: _dreams.length,
        itemBuilder: (context, index) {
          final dream = _dreams[index];
          return DreamCard(
            dream: dream,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DreamDetailScreen(dream: dream),
                ),
              );
              if (result == true) {
                _loadDreams();
                widget.onRefresh?.call();
              }
            },
            onDelete: () => _deleteDream(dream),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;
    IconData icon;

    switch (widget.category) {
      case DreamCategory.savings:
        message = '还没有存钱梦想\n点击下方按钮添加第一个梦想';
        icon = Icons.savings;
        break;
      case DreamCategory.time:
        message = '还没有时间梦想\n点击下方按钮添加第一个梦想';
        icon = Icons.access_time;
        break;
      case DreamCategory.future:
        message = '还没有将来也许的梦想\n点击下方按钮添加第一个梦想';
        icon = Icons.auto_awesome;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
