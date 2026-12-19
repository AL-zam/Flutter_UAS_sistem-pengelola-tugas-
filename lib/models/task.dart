class Task {
  final int? id;
  final String title;
  final int courseId;
  final String courseName;
  final DateTime deadline;
  final bool completed;

  Task({
    this.id,
    required this.title,
    required this.courseId,
    required this.courseName,
    required this.deadline,
    this.completed = false,
  });

  // Aturan bisnis: tugas terlambat jika deadline lewat
  // dan statusnya belum selesai.
  bool get isOverdue => !completed && deadline.isBefore(DateTime.now());

  Map<String, dynamic> toMap() => {
    'title': title,
    'course_id': courseId,
    'deadline': deadline.toIso8601String(),
    'is_completed': completed ? 1 : 0,
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    id: map['id'],
    title: map['title'],
    courseId: map['course_id'],
    courseName: map['course_name'] ?? '',
    deadline: DateTime.parse(map['deadline']),
    completed: map['is_completed'] == 1,
  );
}
