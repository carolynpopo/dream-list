import 'package:flutter/material.dart';
import 'models/dream.dart';

void main() {
  runApp(const DreamListApp());
}

class DreamListApp extends StatelessWidget {
  const DreamListApp({super.key});

  // 熊太太风格配色
  static const Color parchmentBg = Color(0xFFF5E9CC);
  static const Color darkBrown = Color(0xFF4A2C0A);
  static const Color gold = Color(0xFFC8943A);
  static const Color warmWhite = Color(0xFFFDFAF3);
  static const Color lightGold = Color(0xFFFFF4D6);
  static const Color subBrown = Color(0xFF8B6840);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '梦想清单',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.light,
          surface: parchmentBg,
          primary: gold,
          onPrimary: Colors.white,
        ),
        scaffoldBackgroundColor: parchmentBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: gold,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: warmWhite,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: gold.withOpacity(0.5), width: 1.5),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: gold,
          foregroundColor: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1; // 默认显示101梦想清单

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedIndex == 0
          ? const _DreamListPreview()
          : const _PyramidPreview(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        backgroundColor: DreamListApp.warmWhite,
        indicatorColor: DreamListApp.gold.withOpacity(0.2),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings, color: DreamListApp.gold),
            label: '梦想储蓄罐',
          ),
          NavigationDestination(
            icon: Icon(Icons.format_list_numbered_outlined),
            selectedIcon: Icon(Icons.format_list_numbered, color: DreamListApp.gold),
            label: '101梦想清单',
          ),
        ],
      ),
    );
  }
}

/// 梦想储蓄罐预览（简化版）
class _DreamListPreview extends StatelessWidget {
  const _DreamListPreview();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('梦想储蓄罐'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '存钱'),
              Tab(text: '存时间'),
              Tab(text: '将来也许'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('存钱梦想')),
            Center(child: Text('存时间梦想')),
            Center(child: Text('将来也许梦想')),
          ],
        ),
      ),
    );
  }
}

/// 101梦想清单预览 - 熊太太风格
class _PyramidPreview extends StatefulWidget {
  const _PyramidPreview();

  @override
  State<_PyramidPreview> createState() => _PyramidPreviewState();
}

class _PyramidPreviewState extends State<_PyramidPreview> {
  final List<PyramidLevel> _levels = PyramidLevel.values.toList();

  // 模拟梦想数据 - 从上到下：基础层→关系层→成长层→贡献层
  final Map<PyramidLevel, List<Map<String, String>>> _pyramidDreams = {
    PyramidLevel.foundation: [
      {'title': '每年体检', 'note': '保持健康'},
      {'title': '存一笔紧急备用金', 'note': '6个月生活费'},
      {'title': '买一套房子', 'note': '安定下来'},
      {'title': '瑜伽练习', 'note': '100次'},
    ],
    PyramidLevel.relationship: [
      {'title': '每周和家人通话', 'note': '关心父母'},
      {'title': '维护老朋友关系', 'note': '定期聚会'},
      {'title': '找到理想伴侣', 'note': '建立家庭'},
    ],
    PyramidLevel.growth: [
      {'title': '学会一门外语', 'note': '英语或日语'},
      {'title': '读100本书', 'note': '拓宽视野'},
      {'title': '考取专业证书', 'note': '提升竞争力'},
    ],
    PyramidLevel.contribution: [
      {'title': '参与公益活动', 'note': '帮助他人'},
      {'title': '培养下一代', 'note': 'mentorship'},
      {'title': '留下人生著作', 'note': '传承思想'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DreamListApp.parchmentBg,
      appBar: AppBar(
        title: const Text(
          '101梦想清单',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        centerTitle: true,
      ),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 顶部装饰 - 皇冠
        const Center(
          child: Icon(
            Icons.workspace_premium,
            size: 48,
            color: DreamListApp.gold,
          ),
        ),
        const SizedBox(height: 8),

        // 主标题
        const Center(
          child: Text(
            '如果一切皆有可能',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: DreamListApp.darkBrown,
            ),
          ),
        ),
        const SizedBox(height: 4),

        // 副标题
        const Center(
          child: Text(
            '你最想拥有什么？',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: DreamListApp.subBrown,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 金色分隔线
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                DreamListApp.gold,
                DreamListApp.gold,
                Colors.transparent,
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 金字塔层级 - 从上到下：基础层(1)→关系层(2)→成长层(3)→贡献层(4)
        ..._levels.map((level) => _buildLevelCard(level)),

        // 底部金句
        const SizedBox(height: 24),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DreamListApp.warmWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: DreamListApp.gold.withOpacity(0.3)),
          ),
          child: const Column(
            children: [
              Icon(Icons.format_quote, color: DreamListApp.gold, size: 24),
              SizedBox(height: 8),
              Text(
                '「梦想是一定要有的，因为它一定能实现」',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: DreamListApp.darkBrown,
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '— 熊太太出品',
                style: TextStyle(fontSize: 12, color: DreamListApp.subBrown),
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildLevelCard(PyramidLevel level) {
    final dreams = _pyramidDreams[level] ?? [];
    final color = Color(level.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: DreamListApp.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DreamListApp.gold.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: DreamListApp.gold.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 层级标题栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
              border: Border(bottom: BorderSide(color: color.withOpacity(0.3))),
            ),
            child: Row(
              children: [
                // 金色编号
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: DreamListApp.gold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${_levels.indexOf(level) + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.displayName,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(fontSize: 12, color: color.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: DreamListApp.gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DreamListApp.gold.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${dreams.length}个',
                    style: const TextStyle(
                      fontSize: 12,
                      color: DreamListApp.gold,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 梦想列表
          dreams.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('点击+添加梦想', style: TextStyle(color: DreamListApp.subBrown))),
                )
              : Column(
                  children: dreams.asMap().entries.map((entry) {
                    final index = entry.key;
                    final dream = entry.value;
                    final isLast = index == dreams.length - 1;

                    return Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border.all(color: DreamListApp.gold, width: 2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          title: Text(
                            dream['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: DreamListApp.darkBrown,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: dream['note']?.isNotEmpty == true
                              ? Text(
                                  '「${dream['note']}」',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: DreamListApp.subBrown,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              : null,
                          trailing: Icon(Icons.check_circle_outline, color: DreamListApp.gold.withOpacity(0.5)),
                        ),
                        if (!isLast)
                          Divider(
                            height: 1,
                            color: DreamListApp.gold.withOpacity(0.15),
                            indent: 56,
                          ),
                      ],
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }
}
