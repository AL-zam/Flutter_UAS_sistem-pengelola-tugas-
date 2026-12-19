# Diagram Arsitektur TaskMate

Diagram ini menunjukkan bagaimana aplikasi TaskMate memproses data saat pengguna menambahkan tugas baru, mulai dari input pengguna sampai data disimpan ke database dan ditampilkan kembali.

## Diagram Arsitektur

```mermaid
flowchart TD
    A[Pengguna] --> B[View - HomePage]
    B --> C[ViewModel - TaskViewModel]
    C --> D[Repository - TaskRepository]
    D --> E[DatabaseHelper]
    E --> F[(SQLite Database)]

    F --> E
    E --> D
    D --> C
    C --> B
    B --> G[Tampilan diperbarui]
```

## Penjelasan Alur

1. Pengguna membuka halaman utama TaskMate, lalu mengisi form untuk menambahkan tugas.
2. Data yang dimasukkan diterima oleh HomePage sebagai bagian dari View.
3. Data diteruskan ke TaskViewModel untuk diproses.
4. TaskViewModel memanggil TaskRepository untuk mengatur proses penyimpanan data.
5. TaskRepository meneruskan data ke DatabaseHelper.
6. DatabaseHelper menyimpan data tugas ke SQLite.
7. Setelah data berhasil disimpan, daftar tugas dimuat ulang.
8. Data terbaru dikirim kembali melalui bagian ViewModel dan ditampilkan di halaman utama TaskMate.

## Fungsi Setiap Bagian

- **View:** Menampilkan halaman aplikasi dan menerima input dari pengguna. Pada TaskMate, bagian ini terdapat di `main.dart`.
- **ViewModel:** Mengatur data dan proses yang berhubungan dengan tampilan, seperti menambahkan, mengubah, dan menghapus tugas. Bagian ini terdapat di `task_viewmodel.dart`.
- **Repository:** Menghubungkan ViewModel dengan bagian database agar proses pengelolaan data lebih teratur. Bagian ini terdapat di `task_repository.dart`.
- **Model:** Menentukan struktur data yang digunakan aplikasi, seperti data tugas dan mata kuliah. Bagian ini terdapat di folder `models`.
- **DatabaseHelper:** Menangani proses pembuatan tabel serta operasi tambah, tampil, ubah, dan hapus data. Bagian ini terdapat di `database_helper.dart`.
- **SQLite:** Menyimpan data mata kuliah dan tugas secara lokal di perangkat.

## Database

TaskMate menggunakan dua tabel yang saling berhubungan, yaitu:

1. **courses:** Menyimpan data mata kuliah.
2. **tasks:** Menyimpan data tugas kuliah, termasuk judul, mata kuliah, deadline, dan status penyelesaian.

Kedua tabel terhubung melalui `course_id` yang menjadi Foreign Key pada tabel tasks dan mengarah ke `id` pada tabel courses.

## Kesimpulan

TaskMate menggunakan arsitektur MVVM supaya kode aplikasi lebih rapi dan setiap bagian punya tugas masing-masing. Repository digunakan sebagai penghubung antara ViewModel dan database. Sementara itu, SQLite digunakan untuk menyimpan data secara lokal di perangkat.

Dengan penyimpanan tersebut, pengguna tetap bisa membuka dan mengelola data tugas meskipun tidak terhubung ke internet. Data juga tetap tersedia setelah aplikasi ditutup dan dibuka kembali.