import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taskmate/database/database_helper.dart';
import 'package:taskmate/models/task.dart';
import 'package:taskmate/repositories/task_repository.dart';
import 'package:taskmate/viewmodels/task_viewmodel.dart';

// Tes perubahan state TaskViewModel setelah data mata kuliah berubah.
void main() {
  late DatabaseHelper helper;
  late TaskViewModel vm;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    helper = DatabaseHelper.forTesting(inMemoryDatabasePath);
    vm = TaskViewModel(repository: TaskRepository(db: helper));
  });

  tearDown(() async {
    vm.dispose();
    await helper.close();
  });

  Future<void> addTaskTo(int courseId) {
    return vm.addTask(
      Task(
        title: 'Tugas besar',
        courseId: courseId,
        courseName: '',
        deadline: DateTime(2030, 1, 1),
      ),
    );
  }

  test('addCourse memperbarui daftar dan memberi tahu listener', () async {
    var notifications = 0;
    vm.addListener(() => notifications++);

    final error = await vm.addCourse('  Jaringan Komputer  ');

    expect(error, isNull);
    expect(vm.courses.map((c) => c.name), ['Jaringan Komputer']);
    expect(vm.isLoading, false);
    expect(notifications, greaterThan(0));
  });

  test('addCourse menolak nama kosong dan state tidak berubah', () async {
    final error = await vm.addCourse('   ');

    expect(error, 'Nama mata kuliah wajib diisi.');
    expect(vm.courses, isEmpty);
  });

  test('addCourse memberi pesan jelas untuk nama duplikat', () async {
    await vm.addCourse('Basis Data');

    final error = await vm.addCourse('basis data');

    expect(error, contains('sudah ada'));
    expect(vm.courses.length, 1);
  });

  test('updateCourse memperbarui nama pada mata kuliah dan tugas', () async {
    await vm.addCourse('Basis Data');
    await addTaskTo(vm.courses.first.id!);

    final error = await vm.updateCourse(vm.courses.first.id!, 'Basis Data 2');

    expect(error, isNull);
    expect(vm.courses.first.name, 'Basis Data 2');
    expect(vm.tasks.first.courseName, 'Basis Data 2');
  });

  test('deleteCourse ditolak saat dipakai tugas, berhasil setelah dilepas', () async {
    await vm.addCourse('Basis Data');
    await addTaskTo(vm.courses.first.id!);

    final rejected = await vm.deleteCourse(vm.courses.first);

    expect(rejected, contains('masih dipakai oleh 1 tugas'));
    expect(vm.courses.length, 1);

    await vm.deleteTask(vm.tasks.first.id!);
    final accepted = await vm.deleteCourse(vm.courses.first);

    expect(accepted, isNull);
    expect(vm.courses, isEmpty);
  });
}
