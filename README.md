\# TaskMate



\## 1. Tentang Aplikasi



TaskMate adalah aplikasi sederhana untuk membantu mahasiswa mengatur tugas kuliah. Dengan aplikasi ini, pengguna bisa mencatat tugas, memilih mata kuliah, menentukan deadline, dan melihat tugas mana yang sudah selesai atau belum.



Aplikasi ini dibuat menggunakan Flutter dan bisa digunakan tanpa koneksi internet karena datanya disimpan langsung di database SQLite pada perangkat.



\## 2. Fitur yang Ada



Beberapa fitur yang tersedia di TaskMate:

\- Menambahkan mata kuliah.

\- Menambahkan tugas beserta deadline.

\- Mengedit dan menghapus tugas.

\- Mengubah status tugas menjadi selesai atau belum selesai.

\- Mencari tugas berdasarkan judul atau nama mata kuliah.

\- Memfilter tugas berdasarkan status.

\- Menampilkan tanda jika tugas sudah melewati deadline.

\- Menyimpan data agar tidak hilang saat aplikasi ditutup.



\## 3. Teknologi yang Digunakan



\- Flutter untuk membuat aplikasi.

\- Dart sebagai bahasa pemrograman.

\- Provider untuk mengelola state aplikasi.

\- SQLite untuk menyimpan data secara lokal.



\## 4. Struktur Aplikasi



Aplikasi ini menggunakan pola arsitektur MVVM yang dibagi menjadi beberapa bagian:



\- \*\*View:\*\* Bagian tampilan yang digunakan oleh pengguna.

\- \*\*ViewModel:\*\* Mengatur data dan proses yang berjalan pada aplikasi.

\- \*\*Repository:\*\* Menghubungkan ViewModel dengan database.

\- \*\*Database:\*\* Tempat menyimpan data mata kuliah dan tugas.



Alur kerjanya:



View → ViewModel → Repository → Database



\## 5. Database



TaskMate menggunakan dua tabel yang saling berhubungan.



\*\*Tabel courses\*\*

\- id: ID mata kuliah.

\- name: Nama mata kuliah.



\*\*Tabel tasks\*\*

\- id: ID tugas.

\- title: Judul tugas.

\- course\_id: ID mata kuliah yang dipilih.

\- deadline: Batas waktu pengumpulan tugas.

\- is\_completed: Status tugas, selesai atau belum selesai.



Hubungan kedua tabel menggunakan `course\_id` sebagai foreign key.



\## 6. Cara Menjalankan Aplikasi



Pastikan Flutter sudah terpasang, lalu jalankan perintah berikut di terminal:



```bash

flutter pub get

flutter run

```



\## 7. Pengujian



Pengujian otomatis dijalankan menggunakan perintah:



```bash

flutter test

```



Ada 3 pengujian yang sudah berhasil dijalankan, yaitu:

1\. Memastikan tugas yang sudah melewati deadline dan belum selesai terdeteksi sebagai tugas terlambat.

2\. Memastikan tugas yang sudah selesai tidak dianggap terlambat.

3\. Memastikan data tugas berhasil disimpan dan dibaca kembali dari database.



Hasil pengujian: \*\*All tests passed!\*\*



\## 8. Penggunaan Offline



TaskMate menggunakan SQLite sebagai penyimpanan lokal. Jadi, pengguna tetap bisa menambahkan, mengedit, melihat, dan menghapus tugas meskipun tidak terhubung ke internet.

