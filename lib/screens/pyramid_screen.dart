import 'package:flutter/material.dart';
import '../models/dream.dart';

/// 101梦想清单 - 人生金字塔 (熊太太风格)
class PyramidListScreen extends StatefulWidget {
  const PyramidListScreen({super.key});

  @override
  State<PyramidListScreen> createState() => _PyramidListScreenState();
}

class _PyramidListScreenState extends State<PyramidListScreen> {
  // 模拟维度数据（可增删改）
  List<PyramidLevel> _levels = PyramidLevel.values.toList();

  // 模拟梦想数据
  final Map<PyramidLevel, List<Map<String, String>>> _pyramidDreams = {
    PyramidLevel.foundation: [
      {'title': '每年体检', 'note': '保持健康'},
      {'title': '存一笔紧急备用金', 'note': '6个月生活费'},
      {'title': '买一套房子', 'note': '安定下来'},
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

  // 熊太太风格配色
  static const Color parchmentBg = Color(0xFFF5E9CC);
  static const Color darkBrown = Color(0xFF4A2C0A);
  static const Color gold = Color(0xFFC8943A);
  static const Color warmWhite = Color(0xFFFDFAF3);
  static const Color lightGold = Color(0xFFFFF4D6);
  static const Color subBrown = Color(0xFF8B6840);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: parchmentBg,
      appBar: AppBar(
        backgroundColor: gold,
        title: const Text(
          '101梦想清单',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: _showLevelSettings,
          ),
        ],
      ),
      body: _buildPyramidView(),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewDream,
        backgroundColor: gold,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  /// 构建金字塔视图
  Widget _buildPyramidView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 顶部装饰 - 皇冠
        const Center(
          child: Icon(
            Icons.workspace_premium,
            size: 48,
            color: gold,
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
              color: darkBrown,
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
              color: subBrown,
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
              colors: [Colors.transparent, gold, gold, Colors.transparent],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // 从下到上构建金字塔层级
        ..._levels.reversed.map((level) => _buildLevelCard(level)),

        // 底部金句
        const SizedBox(height: 24),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: warmWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: gold.withOpacity(0.3)),
          ),
          child: const Column(
            children: [
              Icon(Icons.format_quote, color: gold, size: 24),
              SizedBox(height: 8),
              Text(
                '「梦想是一定要有的，因为它一定能实现」',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: darkBrown,
                  fontStyle: FontStyle.italic,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '— 熊太太出品',
                style: TextStyle(
                  fontSize: 12,
                  color: subBrown,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  /// 构建单个层级卡片
  Widget _buildLevelCard(PyramidLevel level) {
    final dreams = _pyramidDreams[level] ?? [];
    final color = Color(level.colorValue);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gold.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 层级标题栏 - 带金色装饰
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
              border: Border(
                bottom: BorderSide(color: color.withOpacity(0.3)),
              ),
            ),
            child: Row(
              children: [
                // 金色编号
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: gold,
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: color.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: gold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: gold.withOpacity(0.3)),
                  ),
                  child: Text(
                    '${dreams.length}个',
                    style: const TextStyle(
                      fontSize: 12,
                      color: gold,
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
                  child: Center(
                    child: Text(
                      '点击下方 + 添加梦想',
                      style: TextStyle(color: subBrown),
                    ),
                  ),
                )
              : Column(
                  children: dreams.asMap().entries.map((entry) {
                    final index = entry.key;
                    final dream = entry.value;
                    final isLast = index == dreams.length - 1;

                    return Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              border: Border.all(color: gold, width: 2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.transparent,
                              ),
                            ),
                          ),
                          title: Text(
                            dream['title'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: darkBrown,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: dream['note']?.isNotEmpty == true
                              ? Text(
                                  '「${dream['note']}」',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: subBrown,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              : null,
                          trailing: IconButton(
                            icon: Icon(
                              Icons.check_circle_outline,
                              color: gold.withOpacity(0.5),
                            ),
                            onPressed: () {},
                          ),
                        ),
                        if (!isLast)
                          Divider(
                            height: 1,
                            color: gold.withOpacity(0.15),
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

  /// 显示维度设置
  void _showLevelSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: parchmentBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _LevelSettingsSheet(
        levels: _levels,
        onLevelsChanged: (levels) {
          setState(() {
            _levels = levels;
          });
        },
      ),
    );
  }

  /// 添加新梦想
  void _addNewDream() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: parchmentBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AddPyramidDreamSheet(
        levels: _levels,
        onSave: (level, title, note) {
          setState(() {
            _pyramidDreams[level] ??= [];
            _pyramidDreams[level]!.add({'title': title, 'note': note});
          });
        },
      ),
    );
  }
}

/// 维度设置底部Sheet
class _LevelSettingsSheet extends StatefulWidget {
  final List<PyramidLevel> levels;
  final Function(List<PyramidLevel>) onLevelsChanged;

  const _LevelSettingsSheet({
    required this.levels,
    required this.onLevelsChanged,
  });

  @override
  State<_LevelSettingsSheet> createState() => _LevelSettingsSheetState();
}

class _LevelSettingsSheetState extends State<_LevelSettingsSheet> {
  late List<PyramidLevel> _levels;

  static const Color parchmentBg = Color(0xFFF5E9CC);
  static const Color darkBrown = Color(0xFF4A2C0A);
  static const Color gold = Color(0xFFC8943A);

  @override
  void initState() {
    super.initState();
    _levels = List.from(widget.levels);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: parchmentBg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '维度管理',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: darkBrown),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...PyramidLevel.values.map((level) {
            final isEnabled = _levels.contains(level);
            return CheckboxListTile(
              title: Text(level.displayName, style: const TextStyle(color: darkBrown)),
              subtitle: Text(level.description, style: const TextStyle(color: Color(0xFF8B6840))),
              value: isEnabled,
              activeColor: gold,
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    if (!_levels.contains(level)) {
                      _levels.add(level);
                    }
                  } else {
                    _levels.remove(level);
                  }
                });
              },
            );
          }),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                widget.onLevelsChanged(_levels);
                Navigator.pop(context);
              },
              child: const Text('保存'),
            ),
          ),
        ],
      ),
    );
  }
}

/// 添加101梦想底部Sheet
class _AddPyramidDreamSheet extends StatefulWidget {
  final List<PyramidLevel> levels;
  final Function(PyramidLevel level, String title, String note) onSave;

  const _AddPyramidDreamSheet({
    required this.levels,
    required this.onSave,
  });

  @override
  State<_AddPyramidDreamSheet> createState() => _AddPyramidDreamSheetState();
}

class _AddPyramidDreamSheetState extends State<_AddPyramidDreamSheet> {
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  late PyramidLevel _selectedLevel;

  static const Color parchmentBg = Color(0xFFF5E9CC);
  static const Color darkBrown = Color(0xFF4A2C0A);
  static const Color gold = Color(0xFFC8943A);
  static const Color warmWhite = Color(0xFFFDFAF3);

  @override
  void initState() {
    super.initState();
    _selectedLevel = widget.levels.isNotEmpty
        ? widget.levels.first
        : PyramidLevel.foundation;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        color: parchmentBg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '添加梦想',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: darkBrown),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 选择维度
            const Text(
              '选择维度',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: darkBrown,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: widget.levels.map((level) {
                final isSelected = level == _selectedLevel;
                return ChoiceChip(
                  label: Text(level.displayName),
                  selected: isSelected,
                  selectedColor: gold.withOpacity(0.3),
                  backgroundColor: warmWhite,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedLevel = level;
                      });
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // 梦想标题
            TextField(
              controller: _titleController,
              style: const TextStyle(color: darkBrown),
              decoration: InputDecoration(
                labelText: '梦想名称',
                hintText: '例如：学会游泳',
                filled: true,
                fillColor: warmWhite,
                labelStyle: const TextStyle(color: Color(0xFF8B6840)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: gold.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: gold.withOpacity(0.3)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 备注
            TextField(
              controller: _noteController,
              style: const TextStyle(color: darkBrown),
              maxLines: 2,
              decoration: InputDecoration(
                labelText: '备注（可选）',
                hintText: '添加一些说明...',
                filled: true,
                fillColor: warmWhite,
                labelStyle: const TextStyle(color: Color(0xFF8B6840)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: gold.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: gold.withOpacity(0.3)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (_titleController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('请输入梦想名称')),
                    );
                    return;
                  }
                  widget.onSave(
                    _selectedLevel,
                    _titleController.text.trim(),
                    _noteController.text.trim(),
                  );
                  Navigator.pop(context);
                },
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
