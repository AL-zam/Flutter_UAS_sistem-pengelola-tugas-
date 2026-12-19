import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/models/task.dart';

void main() {
  group('Task business rules', () {
    test('Tugas yang deadline-nya lewat dan belum selesai adalah overdue', () {
      final task = Task(
        title: 'Tugas Flutter',
        courseId: 1,
        courseName: 'Pemrograman Mobile',
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        completed: false,
      );

      expect(task.isOverdue, true);
    });

    test('Tugas selesai tidak dihitung overdue', () {
      final task = Task(
        title: 'Tugas Basis Data',
        courseId: 2,
        courseName: 'Basis Data',
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        completed: true,
      );

      expect(task.isOverdue, false);
    });
  });
}
