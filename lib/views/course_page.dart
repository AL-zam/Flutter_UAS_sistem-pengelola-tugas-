import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../viewmodels/task_viewmodel.dart';

/// Halaman pengelolaan mata kuliah (data induk): lihat, tambah, ubah, hapus.
/// View hanya menampilkan state dan meneruskan aksi ke [TaskViewModel].
class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kelola Mata Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Mata Kuliah'),
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(BuildContext context, TaskViewModel vm) {
    if (vm.isLoading && vm.courses.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.error != null && vm.courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 10),
              const Text('Mata kuliah gagal dimuat.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: vm.loadData,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.courses.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_outlined, size: 48, color: Colors.grey),
              SizedBox(height: 10),
              Text('Belum ada mata kuliah.'),
              Text(
                'Tambahkan mata kuliah agar bisa membuat tugas.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
      itemCount: vm.courses.length,
      itemBuilder: (context, index) => _courseCard(context, vm.courses[index]),
    );
  }

  Widget _courseCard(BuildContext context, Course course) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.school_outlined)),
        title: Text(
          course.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          course.taskCount == 0
              ? 'Belum ada tugas'
              : '${course.taskCount} tugas',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _showForm(context, course: course);
            if (value == 'delete') _confirmDelete(context, course);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Ubah')),
            PopupMenuItem(value: 'delete', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }

  Future<void> _showForm(BuildContext context, {Course? course}) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _CourseFormDialog(course: course),
    );

    if (saved == true && context.mounted) {
      _showMessage(
        context,
        course == null
            ? 'Mata kuliah berhasil ditambahkan.'
            : 'Mata kuliah berhasil diperbarui.',
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final vm = context.read<TaskViewModel>();

    // Mata kuliah yang masih dipakai tugas tidak boleh dihapus.
    if (course.taskCount > 0) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Mata kuliah tidak bisa dihapus'),
          content: Text(
            '"${course.name}" masih dipakai oleh ${course.taskCount} tugas. '
            'Hapus atau pindahkan tugas tersebut ke mata kuliah lain '
            'terlebih dahulu.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text('Mata kuliah "${course.name}" akan dihapus.'),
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

    if (confirm != true || !context.mounted) return;

    final error = await vm.deleteCourse(course);
    if (!context.mounted) return;

    _showMessage(
      context,
      error ?? 'Mata kuliah "${course.name}" berhasil dihapus.',
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Dialog tambah/ubah mata kuliah. Pesan kesalahan (kosong, duplikat) tampil
/// langsung di bawah kolom input.
class _CourseFormDialog extends StatefulWidget {
  const _CourseFormDialog({this.course});

  final Course? course;

  @override
  State<_CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<_CourseFormDialog> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.course?.name ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;

    setState(() {
      _saving = true;
      _errorText = null;
    });

    final vm = context.read<TaskViewModel>();
    final course = widget.course;

    final error = course == null
        ? await vm.addCourse(_controller.text)
        : await vm.updateCourse(course.id!, _controller.text);

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _saving = false;
        _errorText = error;
      });
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.course != null;

    return AlertDialog(
      title: Text(isEdit ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        enabled: !_saving,
        maxLength: TaskViewModel.maxCourseNameLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Nama mata kuliah',
          hintText: 'Contoh: Basis Data',
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    );
  }
}
