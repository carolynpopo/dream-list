import 'package:flutter/material.dart';
import '../models/dream.dart';
import '../database/database_helper.dart';
import '../widgets/dream_card.dart';
import 'dream_detail_screen.dart';

/// 梦想列表包装器 - 用于Tab显示
class DreamListScreenWrapper extends StatelessWidget {
  const DreamListScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('梦想储蓄罐'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.savings), text: '存钱'),
              Tab(icon: Icon(Icons.access_time), text: '存时间'),
              Tab(icon: Icon(Icons.auto_awesome), text: '将来也许'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DreamListForCategory(category: DreamCategory.savings),
            _DreamListForCategory(category: DreamCategory.time),
            _DreamListForCategory(category: DreamCategory.future),
          ],
        ),
      ),
    );
  }
}

class _DreamListForCategory extends StatefulWidget {
  final DreamCategory category;

  const _DreamListForCategory({required this.category});

  @override
  State<_DreamListForCategory> createState() => _DreamListForCategoryState();
}

class _DreamListForCategoryState extends State<_DreamListForCategory> {
  List<Dream> _dreams = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDreams();
  }

  Future<void> _loadDreams() async {
    setState(() => _isLoading = true);
    final dreams = await DatabaseHelper.instance.getDreamsByCategory(widget.category);
    setState(() {
      _dreams = dreams;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_dreams.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.savings_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              '还没有${widget.category.displayName}梦想\n点击下方按钮添加',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            ),
          ],
        ),
      );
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
              if (result == true) _loadDreams();
            },
          );
        },
      ),
    );
  }
}
