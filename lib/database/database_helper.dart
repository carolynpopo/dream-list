import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/dream.dart';
import '../models/progress_record.dart';

/// 数据库帮助类
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// 获取数据库实例
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dream_list.db');
    return _database!;
  }

  /// 初始化数据库
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// 创建数据库表
  Future<void> _createDB(Database db, int version) async {
    // 创建梦想表
    await db.execute('''
      CREATE TABLE dreams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_progress REAL NOT NULL DEFAULT 0,
        unit TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 创建进度记录表
    await db.execute('''
      CREATE TABLE progress_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        dream_id INTEGER NOT NULL,
        record_value REAL NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (dream_id) REFERENCES dreams (id) ON DELETE CASCADE
      )
    ''');
  }

  // ==================== 梦想相关操作 ====================

  /// 插入梦想
  Future<int> insertDream(Dream dream) async {
    final db = await database;
    return await db.insert('dreams', dream.toMap());
  }

  /// 获取所有梦想
  Future<List<Dream>> getAllDreams() async {
    final db = await database;
    final result = await db.query('dreams', orderBy: 'created_at DESC');
    return result.map((map) => Dream.fromMap(map)).toList();
  }

  /// 根据分类获取梦想
  Future<List<Dream>> getDreamsByCategory(DreamCategory category) async {
    final db = await database;
    final result = await db.query(
      'dreams',
      where: 'category = ?',
      whereArgs: [category.value],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Dream.fromMap(map)).toList();
  }

  /// 获取单个梦想
  Future<Dream?> getDream(int id) async {
    final db = await database;
    final result = await db.query(
      'dreams',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return Dream.fromMap(result.first);
  }

  /// 更新梦想
  Future<int> updateDream(Dream dream) async {
    final db = await database;
    return await db.update(
      'dreams',
      dream.toMap(),
      where: 'id = ?',
      whereArgs: [dream.id],
    );
  }

  /// 更新梦想进度
  Future<int> updateDreamProgress(int dreamId, double newProgress) async {
    final db = await database;
    final dream = await getDream(dreamId);
    if (dream == null) return 0;

    final isCompleted = newProgress >= dream.targetAmount;
    return await db.update(
      'dreams',
      {
        'current_progress': newProgress,
        'is_completed': isCompleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [dreamId],
    );
  }

  /// 删除梦想
  Future<int> deleteDream(int id) async {
    final db = await database;
    // 先删除关联的进度记录
    await db.delete('progress_records', where: 'dream_id = ?', whereArgs: [id]);
    return await db.delete('dreams', where: 'id = ?', whereArgs: [id]);
  }

  /// 获取各分类梦想统计
  Future<Map<String, int>> getCategoryStats() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT category, COUNT(*) as count, SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completed
      FROM dreams
      GROUP BY category
    ''');

    final stats = <String, int>{
      'total': 0,
      'completed': 0,
      'savings': 0,
      'time': 0,
      'future': 0,
    };

    for (final row in result) {
      final category = row['category'] as String;
      final count = row['count'] as int;
      final completed = row['completed'] as int;

      stats[category] = count;
      stats['total'] = (stats['total'] ?? 0) + count;
      stats['completed'] = (stats['completed'] ?? 0) + completed;
    }

    return stats;
  }

  // ==================== 进度记录相关操作 ====================

  /// 插入进度记录
  Future<int> insertProgressRecord(ProgressRecord record) async {
    final db = await database;

    // 插入记录
    final id = await db.insert('progress_records', record.toMap());

    // 更新梦想进度
    final dream = await getDream(record.dreamId);
    if (dream != null) {
      await updateDreamProgress(record.dreamId, dream.currentProgress + record.recordValue);
    }

    return id;
  }

  /// 获取梦想的进度记录
  Future<List<ProgressRecord>> getProgressRecords(int dreamId) async {
    final db = await database;
    final result = await db.query(
      'progress_records',
      where: 'dream_id = ?',
      whereArgs: [dreamId],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => ProgressRecord.fromMap(map)).toList();
  }

  /// 删除进度记录
  Future<int> deleteProgressRecord(int id) async {
    final db = await database;
    return await db.delete('progress_records', where: 'id = ?', whereArgs: [id]);
  }

  /// 关闭数据库
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
