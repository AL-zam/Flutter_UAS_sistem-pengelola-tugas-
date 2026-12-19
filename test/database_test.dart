import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taskmate/database/database_helper.dart';

void main() {
  late DatabaseHelper dbHelper;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dbHelper = DatabaseHelper.instance;

    final db = await dbHelper.database;
    await db.delete('tasks');
    await db.delete('courses');
  });

  test('Data tugas berhasil disimpan dan dibaca dari SQLite', () async {
    final courseId = await dbHelper.insertCourse('Pemrograman Mobile');

    await dbHelper.insertTask({
      'title': 'Membuat aplikasi TaskMate',
      'course_id': courseId,
      'deadline': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'is_completed': 0,
    });

    final tasks = await dbHelper.getTasks();

    expect(tasks.length, 1);
    expect(tasks.first['title'], 'Membuat aplikasi TaskMate');
    expect(tasks.first['course_name'], 'Pemrograman Mobile');
  });
}
