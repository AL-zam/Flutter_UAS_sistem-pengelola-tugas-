## Alur Data: dari Tombol Simpan sampai Daftar Diperbarui

Diagram berikut menelusuri satu alur lengkap: pengguna menekan **Simpan** pada formulir **Tambah Mata Kuliah** sampai daftar di layar ikut berubah.

```mermaid
sequenceDiagram
    actor U as Pengguna
    participant V as CoursePage (View)
    participant VM as TaskViewModel
    participant R as TaskRepository
    participant DB as DatabaseHelper
    participant S as SQLite

    U->>V: Isi nama mata kuliah, tekan Simpan
    V->>VM: addCourse(nama)
    VM->>VM: trim dan validasi nama

    alt nama kosong atau terlalu panjang
        VM-->>V: pesan kesalahan
        V-->>U: pesan tampil di bawah kolom input
    else nama valid
        VM->>R: addCourse(nama)
        R->>DB: courseNameExists(nama)
        DB->>S: SELECT ... WHERE LOWER(name) = LOWER(?)
        S-->>DB: hasil
        alt nama sudah ada
            R-->>VM: DuplicateCourseException
            VM-->>V: pesan "sudah ada"
            V-->>U: pesan tampil di bawah kolom input
        else nama belum ada
            R->>DB: insertCourse(nama)
            DB->>S: INSERT INTO courses
            S-->>DB: id baru
            VM->>R: getCourses() dan getTasks()
            R->>DB: query dengan JOIN
            DB->>S: SELECT ... LEFT JOIN tasks
            S-->>DB: baris data
            R-->>VM: daftar Course dan Task
            VM->>VM: perbarui state, notifyListeners()
            VM-->>V: null (berhasil)
            V-->>U: dialog tertutup, daftar diperbarui, snackbar sukses
        end
    end
```

Setelah `notifyListeners()`, widget yang memakai `context.watch<TaskViewModel>()` dibangun ulang otomatis, sehingga View tidak perlu memuat data sendiri.

### Alur Hapus Mata Kuliah dan Penjagaan Integritas

```mermaid
sequenceDiagram
    actor U as Pengguna
    participant V as CoursePage (View)
    participant VM as TaskViewModel
    participant R as TaskRepository
    participant DB as DatabaseHelper
    participant S as SQLite

    U->>V: Pilih Hapus pada sebuah mata kuliah
    alt masih dipakai tugas (taskCount lebih dari 0)
        V-->>U: dialog penjelasan, tidak bisa dihapus
    else tidak dipakai tugas
        V-->>U: dialog konfirmasi hapus
        U->>V: Konfirmasi Hapus
        V->>VM: deleteCourse(course)
        VM->>R: deleteCourse(id)
        R->>DB: countTasksByCourse(id)
        DB->>S: SELECT COUNT(*) FROM tasks
        S-->>DB: jumlah tugas
        alt jumlah tugas lebih dari 0
            R-->>VM: CourseInUseException
            VM-->>V: pesan penolakan
        else jumlah tugas 0
            R->>DB: deleteCourse(id)
            DB->>S: DELETE FROM courses
            Note over S: ON DELETE RESTRICT menjadi lapis pengaman kedua
            VM->>VM: muat ulang data, notifyListeners()
            VM-->>V: null (berhasil)
            V-->>U: daftar diperbarui, snackbar sukses
        end
    end
```

## Pengelolaan Mata Kuliah (Data Induk)

Halaman **Kelola Mata Kuliah** dibuka lewat ikon topi wisuda di AppBar halaman utama.

| Operasi | Perilaku |
|---|---|
| Tambah | Nama wajib diisi, maksimal 60 karakter, tidak boleh sama dengan mata kuliah lain (tanpa membedakan huruf besar kecil). |
| Lihat | Daftar urut abjad beserta jumlah tugas pada tiap mata kuliah. |
| Ubah | Aturan nama sama seperti tambah. Nama baru langsung tampil pada semua tugas terkait. |
| Hapus | Ditolak bila masih dipakai tugas. Bila tidak dipakai, pengguna diminta konfirmasi lebih dulu. |

Integritas relasi dijaga dua lapis: pengecekan di `TaskRepository` yang memberi pesan jelas, dan foreign key `ON DELETE RESTRICT` di SQLite sebagai pengaman terakhir.

## Hasil Uji Manual Mata Kuliah (isi setelah dicoba di perangkat)

| No. | Skenario | Hasil |
|---|---|---|
| 1 | Tambah mata kuliah baru | |
| 2 | Tambah dengan nama kosong menampilkan pesan | |
| 3 | Tambah nama duplikat (misal "basis data" saat "Basis Data" ada) menampilkan pesan | |
| 4 | Ubah nama mata kuliah, nama pada tugas ikut berubah | |
| 5 | Hapus mata kuliah yang masih dipakai tugas ditolak | |
| 6 | Hapus mata kuliah tanpa tugas, muncul konfirmasi lalu terhapus | |
| 7 | Semua langkah di atas dalam mode pesawat | |
| 8 | Tutup paksa aplikasi, buka lagi, data mata kuliah masih ada | |
