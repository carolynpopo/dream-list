import 'package:flutter/material.dart';
import '../models/dream.dart';
import '../database/database_helper.dart';
import 'dream_list_screen.dart';
import 'add_dream_screen.dart';

/// 首页 - 显示3个分类Tab
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, int> _stats = {};

  // 配色
  static const Color primaryColor = Color(0xFFD4A574);
  static const Color backgroundColor = Color(0xFFF5F0E8);
  static const Color textColor = Color(0xFF5D4037);
  static const Color secondaryTextColor = Color(0xFF8D6E63);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStats();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    final stats = await DatabaseHelper.instance.getCategoryStats();
    setState(() {
      _stats = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('梦想清单'),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.savings, size: 22),
              text: '存钱 (${_stats['savings'] ?? 0})',
            ),
            Tab(
              icon: const Icon(Icons.access_time, size: 22),
              text: '存时间 (${_stats['time'] ?? 0})',
            ),
            Tab(
              icon: const Icon(Icons.auto_awesome, size: 22),
              text: '将来也许 (${_stats['future'] ?? 0})',
            ),
          ],
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontSize: 13),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          DreamListScreen(category: DreamCategory.savings, onRefresh: _loadStats),
          DreamListScreen(category: DreamCategory.time, onRefresh: _loadStats),
          DreamListScreen(category: DreamCategory.future, onRefresh: _loadStats),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddDreamScreen(
                initialCategory: DreamCategory.values[_tabController.index],
              ),
            ),
          );
          if (result == true) {
            _loadStats();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('添加梦想'),
      ),
      bottomNavigationBar: _buildStatsBar(),
    );
  }

  Widget _buildStatsBar() {
    final total = _stats['total'] ?? 0;
    final completed = _stats['completed'] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('总计', total.toString(), primaryColor),
          _buildStatItem('已完成', completed.toString(), const Color(0xFF66BB6A)),
          _buildStatItem('进行中', (total - completed).toString(), const Color(0xFF8D6E63)),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: secondaryTextColor,
          ),
        ),
      ],
    );
  }
}
