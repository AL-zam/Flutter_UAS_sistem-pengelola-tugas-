# Diagram Arsitektur TaskMate

Diagram ini menunjukkan bagaimana aplikasi TaskMate memproses data saat pengguna menambahkan tugas baru.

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

## Penjelasan

1. Pengguna membuka halaman utama TaskMate, lalu mengisi form untuk menambahkan tugas.
2. Data yang dimasukkan diterima oleh HomePage sebagai bagian dari View.
3. Data diteruskan ke TaskViewModel untuk diproses.
4. TaskViewModel memanggil TaskRepository untuk mengatur proses penyimpanan data.
5. TaskRepository meneruskan data ke DatabaseHelper.
6. DatabaseHelper menyimpan data tugas ke SQLite.
7. Setelah data berhasil disimpan, daftar tugas dimuat ulang.
8. Hasilnya ditampilkan kembali di halaman utama TaskMate.

## Fungsi Setiap Bagian

- **View:** Menampilkan halaman aplikasi dan menerima input dari pengguna.
- **ViewModel:** Mengatur data dan proses yang berhubungan dengan tampilan.
- **Repository:** Menghubungkan ViewModel dengan bagian database.
- **DatabaseHelper:** Menangani proses tambah, tampil, ubah, dan hapus data.
- **SQLite:** Menyimpan data mata kuliah dan tugas di perangkat.

## Kesimpulan

TaskMate menggunakan arsitektur MVVM supaya kode aplikasi lebih rapi dan setiap bagian punya tugas masing-masing. Data disimpan menggunakan SQLite, jadi pengguna tetap bisa membuka data tugas meskipun aplikasi ditutup atau perangkat sedang tidak terhubung ke internet.