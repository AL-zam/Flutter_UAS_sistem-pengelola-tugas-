import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taskmate/database/database_helper.dart';
import 'package:taskmate/models/task.dart';
import 'package:taskmate/repositories/task_repository.dart';

// Tes CRUD mata kuliah dan integritas relasi pada lapisan data.
// Memakai database in-memory sehingga terpisah dari database aplikasi.
void main() {
  late DatabaseHelper helper;
  late TaskRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    helper = DatabaseHelper.forTesting(inMemoryDatabasePath);
    repository = TaskRepository(db: helper);
  });

  tearDown(() async {
    await helper.close();
  });

  Future<int> addCourseAndGetId(String name) async {
    await repository.addCourse(name);
    final courses = await repository.getCourses();
    return courses.firstWhere((c) => c.name == name).id!;
  }

  Future<void> addTaskTo(int courseId) {
    return repository.addTask(
      Task(
        title: 'Laporan praktikum',
        courseId: courseId,
        courseName: '',
        deadline: DateTime(2030, 1, 1),
      ),
    );
  }

  group('CRUD mata kuliah', () {
    test('menambah mata kuliah lalu membacanya dengan jumlah tugas 0', () async {
      await repository.addCourse('Basis Data');

      final courses = await repository.getCourses();

      expect(courses.length, 1);
      expect(courses.first.name, 'Basis Data');
      expect(courses.first.taskCount, 0);
    });

    test('mengubah nama mata kuliah ikut tampil pada tugas terkait', () async {
      final id = await addCourseAndGetId('Basis Data');
      await addTaskTo(id);

      await repository.updateCourse(id, 'Basis Data Lanjut');

      final courses = await repository.getCourses();
      final tasks = await repository.getTasks();
      expect(courses.first.name, 'Basis Data Lanjut');
      expect(courses.first.taskCount, 1);
      expect(tasks.first.courseName, 'Basis Data Lanjut');
    });

    test('menghapus mata kuliah yang belum dipakai tugas berhasil', () async {
      final id = await addCourseAndGetId('Basis Data');

      await repository.deleteCourse(id);

      expect(await repository.getCourses(), isEmpty);
    });
  });

  group('Integritas relasi mata kuliah dan tugas', () {
    test('menolak hapus mata kuliah yang masih dipakai tugas', () async {
      final id = await addCourseAndGetId('Basis Data');
      await addTaskTo(id);

      await expectLater(
        repository.deleteCourse(id),
        throwsA(isA<CourseInUseException>()),
      );

      // Data induk dan tugas tetap utuh.
      expect((await repository.getCourses()).length, 1);
      expect((await repository.getTasks()).length, 1);

      // Setelah tugasnya dihapus, mata kuliah boleh dihapus.
      final taskId = (await repository.getTasks()).first.id!;
      await repository.deleteTask(taskId);
      await repository.deleteCourse(id);
      expect(await repository.getCourses(), isEmpty);
    });

    test('foreign key SQLite menolak hapus induk (ON DELETE RESTRICT)', () async {
      final courseId = await helper.insertCourse('Jaringan Komputer');
      await helper.insertTask({
        'title': 'Konfigurasi router',
        'course_id': courseId,
        'deadline': DateTime(2030, 1, 1).toIso8601String(),
        'is_completed': 0,
      });

      // Dipanggil langsung ke DatabaseHelper, melewati cek di repository.
      await expectLater(
        helper.deleteCourse(courseId),
        throwsA(isA<DatabaseException>()),
      );
    });
  });

  group('Validasi nama mata kuliah', () {
    test('menolak nama duplikat tanpa membedakan huruf besar kecil', () async {
      await repository.addCourse('Basis Data');

      await expectLater(
        repository.addCourse('basis data'),
        throwsA(isA<DuplicateCourseException>()),
      );
      expect((await repository.getCourses()).length, 1);
    });

    test('mengubah hanya huruf besar kecil nama sendiri diizinkan', () async {
      final id = await addCourseAndGetId('Basis Data');

      await repository.updateCourse(id, 'BASIS DATA');

      expect((await repository.getCourses()).first.name, 'BASIS DATA');
    });
  });
}
