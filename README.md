# TaskMate - Aplikasi Pengelola Tugas Kuliah

## Tentang TaskMate

TaskMate merupakan aplikasi yang dibuat untuk membantu mahasiswa mencatat dan mengatur tugas kuliah. Lewat aplikasi ini, pengguna bisa menambahkan tugas, memilih mata kuliah, mengatur deadline, dan melihat tugas mana yang sudah selesai atau masih harus dikerjakan.

Aplikasi ini dibuat menggunakan Flutter dengan SQLite sebagai tempat penyimpanan data. Jadi, pengguna tetap bisa membuka dan mengelola tugas meskipun HP sedang tidak terhubung ke internet.

## Identitas Kelompok

- **Nama Produk:** TaskMate
- **Pilihan:** Option B - Pengelola Tugas Kuliah
- **Kelas:** TRPL 2C

| No. | Nama | NIM | Jabatan |
|---|---|---|---|
| 1 | Moch. Rizki Agung | 362558302039 | Ketua |
| 2 | Ayu Nandha Rizkie | 362558302095 | Anggota |
| 3 | Ahmad Ilzam Zauqi Ramadan | 362558302032 | Anggota |

## Fitur TaskMate

Di dalam aplikasi TaskMate, ada beberapa fitur yang bisa digunakan:

- Menambahkan tugas kuliah.
- Melihat daftar tugas yang sudah dibuat.
- Mengubah dan menghapus tugas.
- Memilih mata kuliah untuk setiap tugas.
- Mengatur deadline tugas.
- Mencari tugas dan memfilter daftar tugas.
- Melihat tugas yang sudah selesai maupun yang belum selesai.
- Mengetahui tugas yang sudah melewati deadline.
- Menyimpan data di HP menggunakan SQLite, sehingga aplikasi bisa digunakan secara offline.

## Teknologi yang Digunakan

Beberapa teknologi yang digunakan untuk membuat TaskMate yaitu:

- **Flutter dan Dart**, untuk membuat tampilan dan menjalankan aplikasi.
- **Provider**, untuk membantu mengatur perubahan data pada aplikasi.
- **SQLite**, untuk menyimpan data tugas dan mata kuliah.
- **sqflite**, untuk menghubungkan aplikasi Flutter dengan database SQLite.

## Struktur dan Alur Aplikasi

Dalam pembuatannya, TaskMate menggunakan pola MVVM. Tujuannya supaya kode lebih teratur dan setiap bagian punya tugas masing-masing.

Berikut gambaran alur aplikasi TaskMate:

```mermaid
flowchart TD
    A[User] --> B[View - HomePage]
    B --> C[ViewModel - TaskViewModel]
    C --> D[Repository - TaskRepository]
    D --> E[DatabaseHelper]
    E --> F[(SQLite Database)]
    F --> E
    E --> D
    D --> C
    C --> B
```

Penjelasan singkatnya:

- **View:** bagian yang menampilkan aplikasi dan menjadi tempat pengguna berinteraksi.
- **ViewModel:** mengatur data yang ditampilkan dan memberi tahu tampilan ketika ada perubahan.
- **Repository:** menghubungkan ViewModel dengan bagian database.
- **Model:** berisi bentuk data yang digunakan, seperti data tugas dan mata kuliah.
- **DatabaseHelper:** mengurus database, mulai dari membuat tabel sampai menyimpan, mengambil, mengubah, dan menghapus data.

## Database

Untuk menyimpan data, TaskMate menggunakan dua tabel, yaitu `courses` dan `tasks`.

### Tabel courses

Tabel ini digunakan untuk menyimpan daftar mata kuliah.

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key |
| name | TEXT | Nama mata kuliah |

### Tabel tasks

Tabel ini digunakan untuk menyimpan tugas yang dibuat pengguna.

| Kolom | Tipe Data | Keterangan |
|---|---|---|
| id | INTEGER | Primary Key |
| title | TEXT | Judul tugas |
| course_id | INTEGER | Foreign Key dari tabel courses |
| deadline | TEXT | Deadline tugas |
| is_completed | INTEGER | Status tugas |

Kedua tabel tersebut saling terhubung melalui `course_id`. Jadi, setiap tugas yang ditambahkan bisa dikaitkan dengan mata kuliah tertentu.

Database juga menggunakan aturan `ON DELETE RESTRICT`, supaya mata kuliah yang masih dipakai oleh tugas tidak bisa langsung dihapus. Selain itu, ada `ON UPDATE CASCADE` agar perubahan ID mata kuliah ikut diperbarui pada data tugas yang berhubungan.

## Cara Menjalankan Aplikasi

Kalau ingin mencoba TaskMate di laptop atau HP, pastikan Flutter sudah terpasang terlebih dahulu.

1. Clone repository dari GitHub:

```bash
git clone https://github.com/AL-zam/Flutter_UAS_sistem-pengelola-tugas-.git
```

2. Masuk ke folder project:

```bash
cd Flutter_UAS_sistem-pengelola-tugas-
```

3. Instal dependency yang dibutuhkan:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

## Pengujian

Setelah aplikasi selesai dibuat, kami melakukan pengujian untuk melihat apakah fitur-fiturnya sudah berjalan dengan baik.

Pengujian otomatis bisa dijalankan melalui terminal menggunakan perintah:

```bash
flutter test
```

Hasil pengujian otomatis: **3 test berhasil dijalankan.**

### Hasil Pengujian Manual

Selain menggunakan pengujian otomatis, kami juga mencoba fitur aplikasi secara langsung. Berikut hasilnya:

| No. | Fitur yang Diuji | Hasil |
|---|---|---|
| 1 | Menambahkan tugas | Berhasil |
| 2 | Menampilkan daftar tugas | Berhasil |
| 3 | Mengedit tugas | Berhasil |
| 4 | Menghapus tugas | Berhasil |
| 5 | Mencari dan memfilter tugas | Berhasil |
| 6 | Melihat status dan deadline tugas | Berhasil |
| 7 | Menggunakan aplikasi saat mode pesawat aktif | Berhasil |
| 8 | Menutup dan membuka kembali aplikasi untuk mengecek data | Berhasil |

## Struktur Folder

Berikut susunan folder utama yang digunakan dalam project TaskMate:

```text
TaskMate/
├── lib/
│   ├── database/
│   │   └── database_helper.dart
│   ├── models/
│   │   ├── course.dart
│   │   └── task.dart
│   ├── repositories/
│   │   └── task_repository.dart
│   ├── viewmodels/
│   │   └── task_viewmodel.dart
│   └── main.dart
├── test/
│   ├── task_test.dart
│   └── database_test.dart
├── docs/
│   ├── arsitektur.md
│   └── daftar_anggota.md
├── pubspec.yaml
└── README.md
```

## Penutup

Dengan adanya TaskMate, kami berharap mahasiswa bisa lebih mudah mencatat dan mengatur tugas kuliah. Aplikasi ini juga dilengkapi penyimpanan SQLite, sehingga data tetap tersimpan di perangkat dan bisa diakses tanpa koneksi internet.

**TaskMate - Pengelola Tugas Kuliah**