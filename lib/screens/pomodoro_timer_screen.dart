import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/dream.dart';
import '../models/progress_record.dart';
import '../database/database_helper.dart';

/// 番茄钟计时器页面
class PomodoroTimerScreen extends StatefulWidget {
  final Dream dream;

  const PomodoroTimerScreen({super.key, required this.dream});

  @override
  State<PomodoroTimerScreen> createState() => _PomodoroTimerScreenState();
}

class _PomodoroTimerScreenState extends State<PomodoroTimerScreen> {
  // 番茄钟设置
  static const int focusDuration = 25; // 专注时长（分钟）
  static const int shortBreakDuration = 5; // 短休息时长
  static const int longBreakDuration = 15; // 长休息时长

  Timer? _timer;
  int _remainingSeconds = focusDuration * 60;
  bool _isRunning = false;
  bool _isBreak = false;
  int _completedPomodoros = 0;

  // 熊太太风格配色
  static const Color gold = Color(0xFFC8943A);
  static const Color darkBrown = Color(0xFF4A2C0A);
  static const Color warmWhite = Color(0xFFFDFAF3);
  static const Color parchmentBg = Color(0xFFF5E9CC);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _onTimerComplete();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = (_isBreak
          ? (_completedPomodoros % 4 == 0 ? longBreakDuration : shortBreakDuration)
          : focusDuration) * 60;
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });

    if (!_isBreak) {
      // 专注结束，记录进度
      _completedPomodoros++;
      _saveProgress();

      // 显示完成提示
      _showCompletionDialog('专注完成！', '你完成了 ${_completedPomodoros} 个番茄钟');

      setState(() {
        _isBreak = true;
        _remainingSeconds = (_completedPomodoros % 4 == 0
            ? longBreakDuration
            : shortBreakDuration) * 60;
      });
    } else {
      // 休息结束
      setState(() {
        _isBreak = false;
        _remainingSeconds = focusDuration * 60;
      });
      _showCompletionDialog('休息结束！', '准备开始下一个番茄钟');
    }
  }

  Future<void> _saveProgress() async {
    // 保存30分钟的进度（1个番茄钟 = 30分钟实际时间）
    final record = ProgressRecord(
      dreamId: widget.dream.id!,
      recordValue: 30, // 分钟
      note: '番茄钟 #$_completedPomodoros',
    );

    await DatabaseHelper.instance.insertProgressRecord(record);
  }

  void _showCompletionDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('好的'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = _isBreak
        ? 1 - (_remainingSeconds / ((_completedPomodoros % 4 == 0 ? longBreakDuration : shortBreakDuration) * 60))
        : 1 - (_remainingSeconds / (focusDuration * 60));

    return Scaffold(
      backgroundColor: parchmentBg,
      appBar: AppBar(
        title: const Text('番茄钟'),
        backgroundColor: gold,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 梦想信息
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: warmWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: gold.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: gold, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.dream.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: darkBrown,
                          ),
                        ),
                        Text(
                          '目标: ${widget.dream.targetAmount} ${widget.dream.unit}',
                          style: TextStyle(
                            fontSize: 14,
                            color: darkBrown.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 计时器
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 状态标签
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _isBreak ? Colors.green.withOpacity(0.2) : gold.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _isBreak ? '休息时间' : '专注时间',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _isBreak ? Colors.green : gold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 进度圆环
                    SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 背景圆环
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CircularProgressIndicator(
                              value: 1,
                              strokeWidth: 12,
                              backgroundColor: gold.withOpacity(0.1),
                              valueColor: AlwaysStoppedAnimation(gold.withOpacity(0.2)),
                            ),
                          ),
                          // 进度圆环
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CircularProgressIndicator(
                              value: progress.clamp(0, 1),
                              strokeWidth: 12,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation(
                                _isBreak ? Colors.green : gold,
                              ),
                            ),
                          ),
                          // 时间显示
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(_remainingSeconds),
                                style: const TextStyle(
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                  color: darkBrown,
                                ),
                              ),
                              Text(
                                _isBreak ? '休息中...' : '专注中...',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: darkBrown.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 番茄钟计数
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index < (_completedPomodoros % 4)
                                ? gold
                                : gold.withOpacity(0.2),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '今日完成: $_completedPomodoros 个番茄钟',
                      style: TextStyle(
                        fontSize: 14,
                        color: darkBrown.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 控制按钮
            Container(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // 重置按钮
                  _buildControlButton(
                    icon: Icons.refresh,
                    label: '重置',
                    onPressed: _resetTimer,
                    color: Colors.grey,
                  ),
                  // 开始/暂停按钮
                  _buildControlButton(
                    icon: _isRunning ? Icons.pause : Icons.play_arrow,
                    label: _isRunning ? '暂停' : '开始',
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    color: _isBreak ? Colors.green : gold,
                    isLarge: true,
                  ),
                  // 跳过按钮
                  _buildControlButton(
                    icon: Icons.skip_next,
                    label: '跳过',
                    onPressed: () {
                      _timer?.cancel();
                      _onTimerComplete();
                    },
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
    bool isLarge = false,
  }) {
    final size = isLarge ? 72.0 : 56.0;
    final iconSize = isLarge ? 36.0 : 24.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(icon, size: iconSize, color: Colors.white),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
