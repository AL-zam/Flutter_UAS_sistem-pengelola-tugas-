import '../database/database_helper.dart';
import '../models/course.dart';
import '../models/task.dart';

/// Dilempar saat nama mata kuliah sudah dipakai mata kuliah lain.
class DuplicateCourseException implements Exception {
  final String name;
  DuplicateCourseException(this.name);

  @override
  String toString() => 'Mata kuliah "$name" sudah ada.';
}

/// Dilempar saat mata kuliah akan dihapus tetapi masih dipakai oleh tugas.
class CourseInUseException implements Exception {
  final int taskCount;
  CourseInUseException(this.taskCount);

  @override
  String toString() => 'Mata kuliah masih dipakai oleh $taskCount tugas.';
}

class TaskRepository {
  final DatabaseHelper db;

  TaskRepository({DatabaseHelper? db}) : db = db ?? DatabaseHelper.instance;

  // --- Mata kuliah -----------------------------------------------------------

  Future<List<Course>> getCourses() async {
    final data = await db.getCoursesWithTaskCount();
    return data.map((e) => Course.fromMap(e)).toList();
  }

  Future<void> addCourse(String name) async {
    if (await db.courseNameExists(name)) {
      throw DuplicateCourseException(name);
    }
    await db.insertCourse(name);
  }

  Future<void> updateCourse(int id, String name) async {
    if (await db.courseNameExists(name, excludeId: id)) {
      throw DuplicateCourseException(name);
    }
    final changed = await db.updateCourse(id, name);
    if (changed == 0) {
      throw StateError('Mata kuliah tidak ditemukan.');
    }
  }

  /// Hapus mata kuliah hanya jika tidak ada tugas yang memakainya. Foreign key
  /// `ON DELETE RESTRICT` di SQLite menjadi lapis pengaman kedua.
  Future<void> deleteCourse(int id) async {
    final used = await db.countTasksByCourse(id);
    if (used > 0) {
      throw CourseInUseException(used);
    }
    await db.deleteCourse(id);
  }

  // --- Tugas -----------------------------------------------------------------

  Future<List<Task>> getTasks() async {
    final data = await db.getTasks();
    return data.map((e) => Task.fromMap(e)).toList();
  }

  Future<void> addTask(Task task) async {
    await db.insertTask(task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await db.updateTask(task.id!, task.toMap());
  }

  Future<void> deleteTask(int id) async {
    await db.deleteTask(id);
  }
}
