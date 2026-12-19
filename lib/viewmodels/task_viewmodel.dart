import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/task.dart';
import '../repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  static const int maxCourseNameLength = 60;

  final TaskRepository repository;

  TaskViewModel({TaskRepository? repository})
    : repository = repository ?? TaskRepository();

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

  // ---------------------------------------------------------------------------
  // Mata kuliah.
  // Setiap metode mengembalikan null jika berhasil, atau pesan kesalahan yang
  // siap ditampilkan View jika gagal.
  // ---------------------------------------------------------------------------

  String? _validateCourseName(String name) {
    if (name.isEmpty) return 'Nama mata kuliah wajib diisi.';
    if (name.length > maxCourseNameLength) {
      return 'Nama mata kuliah maksimal $maxCourseNameLength karakter.';
    }
    return null;
  }

  Future<String?> addCourse(String name) async {
    final cleanName = name.trim();
    final invalid = _validateCourseName(cleanName);
    if (invalid != null) return invalid;

    try {
      await repository.addCourse(cleanName);
    } on DuplicateCourseException {
      return 'Mata kuliah "$cleanName" sudah ada.';
    } catch (_) {
      return 'Gagal menyimpan mata kuliah. Silakan coba lagi.';
    }

    await loadData();
    return null;
  }

  Future<String?> updateCourse(int id, String name) async {
    final cleanName = name.trim();
    final invalid = _validateCourseName(cleanName);
    if (invalid != null) return invalid;

    try {
      await repository.updateCourse(id, cleanName);
    } on DuplicateCourseException {
      return 'Mata kuliah "$cleanName" sudah ada.';
    } catch (_) {
      return 'Gagal memperbarui mata kuliah. Silakan coba lagi.';
    }

    await loadData();
    return null;
  }

  Future<String?> deleteCourse(Course course) async {
    try {
      await repository.deleteCourse(course.id!);
    } on CourseInUseException catch (e) {
      return 'Mata kuliah "${course.name}" masih dipakai oleh ${e.taskCount} '
          'tugas. Hapus atau pindahkan tugas tersebut terlebih dahulu.';
    } catch (_) {
      return 'Gagal menghapus mata kuliah. Silakan coba lagi.';
    }

    await loadData();
    return null;
  }

  // ---------------------------------------------------------------------------
  // Tugas
  // ---------------------------------------------------------------------------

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
