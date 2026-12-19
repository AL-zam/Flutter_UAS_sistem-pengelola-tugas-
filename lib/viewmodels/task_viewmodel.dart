import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  final TaskRepository repository = TaskRepository();

  List<Course> courses = [];
  List<Task> tasks = [];
  bool isLoading = false;
  String? error;

  Future<void> loadData() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
      tasks = await repository.getTasks();
    } catch (e) {
      error = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> addCourse(String name) async {
    try {
      await repository.addCourse(name);
      await loadData();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await repository.addTask(task);
      await loadData();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await repository.updateTask(task);
      await loadData();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await repository.deleteTask(id);
      await loadData();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}
