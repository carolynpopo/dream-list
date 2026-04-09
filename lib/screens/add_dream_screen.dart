import 'package:flutter/material.dart';
import '../models/dream.dart';
import '../database/database_helper.dart';

/// 添加/编辑梦想屏幕
class AddDreamScreen extends StatefulWidget {
  final Dream? dream;
  final DreamCategory? initialCategory;

  const AddDreamScreen({
    super.key,
    this.dream,
    this.initialCategory,
  });

  @override
  State<AddDreamScreen> createState() => _AddDreamScreenState();
}

class _AddDreamScreenState extends State<AddDreamScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _unitController = TextEditingController();

  DreamCategory _selectedCategory = DreamCategory.savings;
  bool _isLoading = false;

  bool get _isEditing => widget.dream != null;

  @override
  void initState() {
    super.initState();
    if (widget.dream != null) {
      _titleController.text = widget.dream!.title;
      _targetController.text = widget.dream!.targetAmount.toString();
      _unitController.text = widget.dream!.unit;
      _selectedCategory = widget.dream!.category;
    } else if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
      _setDefaultUnit();
    }
  }

  void _setDefaultUnit() {
    switch (_selectedCategory) {
      case DreamCategory.savings:
        if (_unitController.text.isEmpty) _unitController.text = '元';
        break;
      case DreamCategory.time:
        if (_unitController.text.isEmpty) _unitController.text = '小时';
        break;
      case DreamCategory.future:
        if (_unitController.text.isEmpty) _unitController.text = '个';
        break;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _saveDream() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dream = Dream(
        id: widget.dream?.id,
        title: _titleController.text.trim(),
        category: _selectedCategory,
        targetAmount: double.parse(_targetController.text),
        currentProgress: widget.dream?.currentProgress ?? 0,
        unit: _unitController.text.trim(),
        createdAt: widget.dream?.createdAt,
        isCompleted: widget.dream?.isCompleted ?? false,
      );

      if (_isEditing) {
        await DatabaseHelper.instance.updateDream(dream);
      } else {
        await DatabaseHelper.instance.insertDream(dream);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑梦想' : '添加梦想'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 分类选择
            Text(
              '选择分类',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<DreamCategory>(
              segments: DreamCategory.values.map((category) {
                return ButtonSegment(
                  value: category,
                  label: Text(category.displayName),
                  icon: Icon(_getCategoryIcon(category)),
                );
              }).toList(),
              selected: {_selectedCategory},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedCategory = selection.first;
                  _setDefaultUnit();
                });
              },
            ),
            const SizedBox(height: 24),

            // 梦想名称
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '梦想名称',
                hintText: '例如：买一辆车',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入梦想名称';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // 目标值
            TextFormField(
              controller: _targetController,
              decoration: const InputDecoration(
                labelText: '目标值',
                hintText: '例如：10000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.track_changes),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入目标值';
                }
                final number = double.tryParse(value);
                if (number == null || number <= 0) {
                  return '请输入有效的正数';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // 单位
            TextFormField(
              controller: _unitController,
              decoration: const InputDecoration(
                labelText: '单位',
                hintText: '例如：元、小时、本',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.straighten),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入单位';
                }
                return null;
              },
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _saveDream(),
            ),
            const SizedBox(height: 32),

            // 保存按钮
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveDream,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditing ? '保存修改' : '添加梦想',
                        style: const TextStyle(fontSize: 18),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(DreamCategory category) {
    switch (category) {
      case DreamCategory.savings:
        return Icons.savings;
      case DreamCategory.time:
        return Icons.access_time;
      case DreamCategory.future:
        return Icons.auto_awesome;
    }
  }
}
