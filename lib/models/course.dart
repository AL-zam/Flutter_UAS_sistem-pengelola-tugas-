class Course {
  final int? id;
  final String name;

  /// Jumlah tugas yang memakai mata kuliah ini (hasil JOIN, bukan kolom tabel).
  final int taskCount;

  Course({this.id, required this.name, this.taskCount = 0});

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
  };

  factory Course.fromMap(Map<String, dynamic> map) => Course(
    id: map['id'],
    name: map['name'],
    taskCount: (map['task_count'] as int?) ?? 0,
  );
}
