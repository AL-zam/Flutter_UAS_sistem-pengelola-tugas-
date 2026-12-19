import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init('taskmate.db');

  final String _fileName;
  Database? _database;

  DatabaseHelper._init(this._fileName);

  /// Membuat instance terpisah (misalnya dengan [inMemoryDatabasePath]) untuk
  /// pengujian, supaya tes tidak menyentuh database asli aplikasi.
  DatabaseHelper.forTesting(this._fileName);

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB(_fileName);
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<Database> _initDB(String fileName) async {
    final inMemory = fileName == inMemoryDatabasePath;
    final pathName =
        inMemory ? fileName : join(await getDatabasesPath(), fileName);

    return await openDatabase(
      pathName,
      version: 1,
      singleInstance: !inMemory,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE
          )
        ''');

        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            course_id INTEGER NOT NULL,
            deadline TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (course_id) REFERENCES courses(id)
              ON DELETE RESTRICT ON UPDATE CASCADE
          )
        ''');
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Mata kuliah (data induk)
  // ---------------------------------------------------------------------------

  Future<int> insertCourse(String name) async {
    final db = await database;
    return db.insert('courses', {'name': name});
  }

  Future<List<Map<String, dynamic>>> getCourses() async {
    final db = await database;
    return db.query('courses', orderBy: 'name ASC');
  }

  /// Daftar mata kuliah beserta jumlah tugas yang memakainya (kolom task_count).
  Future<List<Map<String, dynamic>>> getCoursesWithTaskCount() async {
    final db = await database;
    return db.rawQuery('''
      SELECT courses.id, courses.name, COUNT(tasks.id) AS task_count
      FROM courses
      LEFT JOIN tasks ON tasks.course_id = courses.id
      GROUP BY courses.id, courses.name
      ORDER BY courses.name COLLATE NOCASE ASC
    ''');
  }

  Future<int> updateCourse(int id, String name) async {
    final db = await database;
    return db.update(
      'courses',
      {'name': name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menghapus mata kuliah. Jika masih dipakai tugas, SQLite menolak lewat
  /// aturan `ON DELETE RESTRICT` dan melempar [DatabaseException].
  Future<int> deleteCourse(int id) async {
    final db = await database;
    return db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countTasksByCourse(int courseId) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tasks WHERE course_id = ?',
      [courseId],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  /// Cek nama mata kuliah yang sudah ada tanpa membedakan huruf besar/kecil.
  /// [excludeId] dipakai saat mengubah, agar mata kuliah itu sendiri diabaikan.
  Future<bool> courseNameExists(String name, {int? excludeId}) async {
    final db = await database;
    final List<Map<String, dynamic>> rows;
    if (excludeId == null) {
      rows = await db.rawQuery(
        'SELECT id FROM courses WHERE LOWER(name) = LOWER(?)',
        [name],
      );
    } else {
      rows = await db.rawQuery(
        'SELECT id FROM courses WHERE LOWER(name) = LOWER(?) AND id != ?',
        [name, excludeId],
      );
    }
    return rows.isNotEmpty;
  }

  // ---------------------------------------------------------------------------
  // Tugas
  // ---------------------------------------------------------------------------

  Future<int> insertTask(Map<String, dynamic> task) async {
    final db = await database;
    return db.insert('tasks', task);
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await database;
    return db.rawQuery('''
      SELECT tasks.*, courses.name AS course_name
      FROM tasks
      INNER JOIN courses ON tasks.course_id = courses.id
      ORDER BY tasks.deadline ASC
    ''');
  }

  Future<int> updateTask(int id, Map<String, dynamic> task) async {
    final db = await database;
    return db.update('tasks', task, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
