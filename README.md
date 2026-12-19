# TaskMate

TaskMate merupakan aplikasi yang dibuat untuk membantu mahasiswa mencatat dan mengatur tugas kuliah. Melalui aplikasi ini, pengguna bisa menyimpan tugas, memilih mata kuliah, menentukan deadline, dan melihat tugas yang sudah atau belum dikerjakan.

Aplikasi ini dibuat menggunakan Flutter dan bisa digunakan tanpa internet karena data disimpan langsung di HP menggunakan SQLite.

## Fitur TaskMate

Beberapa fitur yang tersedia di aplikasi ini yaitu:

- Menambahkan dan mengelola mata kuliah.
- Menambahkan tugas beserta deadline.
- Mengubah dan menghapus tugas.
- Menandai tugas yang sudah selesai.
- Mencari tugas berdasarkan judul.
- Memfilter tugas berdasarkan mata kuliah atau status.
- Menampilkan tanda pada tugas yang sudah melewati deadline tetapi belum selesai.
- Menyimpan data agar tidak hilang saat aplikasi ditutup.

## Teknologi yang Digunakan

- Flutter sebagai framework aplikasi.
- Dart sebagai bahasa pemrograman.
- Provider untuk mengatur perubahan data pada aplikasi.
- SQLite untuk menyimpan data secara lokal.
- Sqflite sebagai penghubung aplikasi dengan SQLite.

## Arsitektur Aplikasi

TaskMate menggunakan arsitektur MVVM. Pembagian ini membuat setiap bagian kode punya tugas masing-masing.

- **View:** Bagian yang menampilkan aplikasi dan menerima input pengguna.
- **ViewModel:** Mengatur data yang digunakan oleh tampilan.
- **Repository:** Menghubungkan ViewModel dengan database.
- **Database:** Menangani proses penyimpanan dan pengambilan data dari SQLite.

### Alur Menambahkan Tugas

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

Saat pengguna menambahkan tugas, data akan diteruskan dari HomePage ke TaskViewModel. Selanjutnya, TaskViewModel memanggil TaskRepository untuk menyimpan data melalui DatabaseHelper ke SQLite. Setelah berhasil, daftar tugas diperbarui dan ditampilkan kembali.

## Database

TaskMate menggunakan dua tabel yang saling berhubungan, yaitu `courses` dan `tasks`.

### Tabel courses

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary key |
| name | TEXT | Nama mata kuliah |

### Tabel tasks

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary key |
| title | TEXT | Judul tugas |
| course_id | INTEGER | Foreign key dari tabel courses |
| deadline | TEXT | Tenggat tugas |
| is_completed | INTEGER | Status tugas |

Tabel `courses` digunakan untuk menyimpan mata kuliah, sedangkan tabel `tasks` digunakan untuk menyimpan tugas. Kolom `course_id` menjadi penghubung antara kedua tabel tersebut.

## Cara Menjalankan Aplikasi

Untuk menjalankan project, buka terminal pada folder TaskMate, kemudian jalankan:

```bash
flutter pub get
flutter run
```

Pastikan perangkat Android sudah terhubung ke komputer jika ingin menjalankan aplikasi langsung di HP.

## Pengujian Otomatis

Pengujian otomatis bisa dijalankan menggunakan perintah:

```bash
flutter test
```

Ada tiga pengujian yang sudah dibuat:

1. Memeriksa apakah tugas yang sudah melewati deadline dan belum selesai terdeteksi sebagai overdue.
2. Memeriksa apakah tugas yang sudah selesai tidak dihitung sebagai overdue.
3. Memeriksa apakah data tugas berhasil disimpan dan dibaca kembali dari SQLite.

Hasil pengujian menunjukkan bahwa ketiga tes berhasil dijalankan.

## Pengujian Manual

Pengujian juga dilakukan langsung pada aplikasi di HP Android.

| No. | Pengujian | Hasil |
|---|---|---|
| 1 | Menambahkan tugas | Berhasil |
| 2 | Melihat daftar tugas | Berhasil |
| 3 | Mengubah tugas | Berhasil |
| 4 | Menghapus tugas | Berhasil |
| 5 | Mencari tugas | Berhasil |
| 6 | Menggunakan filter | Berhasil |
| 7 | Memeriksa penanda overdue | Berhasil |
| 8 | Menutup dan membuka kembali aplikasi | Berhasil |
| 9 | Menggunakan aplikasi dalam mode pesawat | Berhasil |

## Penggunaan Offline

Semua data mata kuliah dan tugas disimpan di SQLite pada perangkat. Jadi, fitur utama TaskMate tetap bisa digunakan tanpa koneksi internet. Data yang sudah disimpan juga tetap tersedia ketika aplikasi ditutup dan dibuka kembali.

## Struktur Folder

```text
lib/
├── database/
│   └── database_helper.dart
├── models/
│   ├── course.dart
│   └── task.dart
├── repositories/
│   └── task_repository.dart
├── viewmodels/
│   └── task_viewmodel.dart
└── main.dart

test/
├── database_test.dart
└── task_test.dart

docs/
└── arsitektur.md
```

## Link Repository

Project TaskMate bisa dilihat melalui link GitHub berikut:

https://github.com/ayunandharizkie/TaskMate