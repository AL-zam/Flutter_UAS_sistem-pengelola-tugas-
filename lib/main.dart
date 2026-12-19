import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/task.dart';
import 'viewmodels/task_viewmodel.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskViewModel()..loadData(),
      child: const TaskMateApp(),
    ),
  );
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskMate',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF526B8A)),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String filter = 'Semua';
  String search = '';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();

    final tasks = vm.tasks.where((task) {
      final keyword = search.toLowerCase();

      final matchSearch =
          task.title.toLowerCase().contains(keyword) ||
          task.courseName.toLowerCase().contains(keyword);

      final matchFilter =
          filter == 'Semua' ||
          (filter == 'Belum selesai' && !task.completed) ||
          (filter == 'Selesai' && task.completed);

      return matchSearch && matchFilter;
    }).toList();

    final pending = vm.tasks.where((t) => !t.completed).length;
    final completed = vm.tasks.where((t) => t.completed).length;
    final overdue = vm.tasks.where((t) => t.isOverdue).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaskMate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => _addCourse(context),
            icon: const Icon(Icons.school_outlined),
            tooltip: 'Tambah mata kuliah',
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _taskForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
      body: vm.isLoading && vm.tasks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: vm.loadData,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text(
                    'Halo, Mahasiswa!',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Atur tugas kuliahmu agar lebih terorganisir.',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _summary('Belum selesai', pending, Colors.orange),
                      const SizedBox(width: 10),
                      _summary('Selesai', completed, Colors.green),
                      const SizedBox(width: 10),
                      _summary('Terlambat', overdue, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 22),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari tugas atau mata kuliah...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => search = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: ['Semua', 'Belum selesai', 'Selesai']
                        .map(
                          (f) => ChoiceChip(
                            label: Text(f),
                            selected: filter == f,
                            onSelected: (_) {
                              setState(() => filter = f);
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Tugas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${tasks.length} tugas',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (vm.error != null)
                    Text(
                      'Terjadi kesalahan: ${vm.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  if (tasks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(35),
                      child: Column(
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text('Belum ada tugas.'),
                          Text(
                            'Tambahkan tugas kuliah pertamamu.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ...tasks.map((task) => _taskCard(context, task)),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _summary(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _taskCard(BuildContext context, Task task) {
    final vm = context.read<TaskViewModel>();

    final isOverdue = !task.completed && task.deadline.isBefore(DateTime.now());

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Checkbox(
              value: task.completed,
              onChanged: (value) {
                vm.updateTask(
                  Task(
                    id: task.id,
                    title: task.title,
                    courseId: task.courseId,
                    courseName: task.courseName,
                    deadline: task.deadline,
                    completed: value ?? false,
                  ),
                );
              },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: task.completed
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.completed ? Colors.grey : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    task.courseName,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Deadline: ${task.deadline.day}/${task.deadline.month}/${task.deadline.year}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.red : Colors.grey,
                    ),
                  ),
                  if (isOverdue)
                    const Text(
                      'Terlambat',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _taskForm(context, task: task);
                }
                if (value == 'delete') {
                  _deleteTask(context, task);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Hapus')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addCourse(BuildContext context) async {
    String name = '';

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Mata Kuliah'),
        content: TextField(
          autofocus: true,
          onChanged: (value) => name = value,
          decoration: const InputDecoration(labelText: 'Nama mata kuliah'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final courseName = name.trim();

              if (courseName.isEmpty) return;

              try {
                await context.read<TaskViewModel>().addCourse(courseName);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              } catch (_) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Mata kuliah sudah ada atau gagal disimpan.',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _taskForm(BuildContext context, {Task? task}) async {
    final vm = context.read<TaskViewModel>();

    await vm.loadData();

    if (!context.mounted) return;

    if (vm.courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan mata kuliah terlebih dahulu.')),
      );
      return;
    }

    String title = task?.title ?? '';
    int courseId = task?.courseId ?? vm.courses.first.id!;

    DateTime deadline =
        task?.deadline ?? DateTime.now().add(const Duration(days: 7));

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(task == null ? 'Tambah Tugas' : 'Edit Tugas'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  autofocus: true,
                  controller: null,
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(
                    labelText: 'Nama tugas',
                    hintText: 'Contoh: Membuat laporan',
                  ),
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<int>(
                  value: courseId,
                  decoration: const InputDecoration(labelText: 'Mata kuliah'),
                  items: vm.courses
                      .map(
                        (c) =>
                            DropdownMenuItem(value: c.id!, child: Text(c.name)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => courseId = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Deadline'),
                  subtitle: Text(
                    '${deadline.day}/${deadline.month}/${deadline.year}',
                  ),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: deadline,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (picked != null && dialogContext.mounted) {
                      setDialogState(() => deadline = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final taskTitle = title.trim();

                if (taskTitle.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Nama tugas wajib diisi.')),
                  );
                  return;
                }

                final course = vm.courses.firstWhere((c) => c.id == courseId);

                final newTask = Task(
                  id: task?.id,
                  title: taskTitle,
                  courseId: courseId,
                  courseName: course.name,
                  deadline: deadline,
                  completed: task?.completed ?? false,
                );

                try {
                  if (task == null) {
                    await vm.addTask(newTask);
                  } else {
                    await vm.updateTask(newTask);
                  }

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                } catch (e) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('Gagal menyimpan tugas: $e')),
                    );
                  }
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteTask(BuildContext context, Task task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tugas?'),
        content: Text('Tugas "${task.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && task.id != null && context.mounted) {
      await context.read<TaskViewModel>().deleteTask(task.id!);
    }
  }
}
