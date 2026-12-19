import '../database/database_helper.dart';
import '../models/course.dart';
import '../models/task.dart';

class TaskRepository {
  final DatabaseHelper db = DatabaseHelper.instance;

  Future<List<Course>> getCourses() async {
    final data = await db.getCourses();
    return data.map((e) => Course.fromMap(e)).toList();
  }

  Future<List<Task>> getTasks() async {
    final data = await db.getTasks();
    return data.map((e) => Task.fromMap(e)).toList();
  }

  Future<void> addCourse(String name) async {
    await db.insertCourse(name);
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
