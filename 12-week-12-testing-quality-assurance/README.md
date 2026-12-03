# Laporan Praktikum Minggu 12: Pengujian & Jaminan Kualitas (Testing & Quality Assurance)

**Nama:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Mata Kuliah:** Pemrograman Mobile  
**Program Studi / Jurusan:** D-IV Teknik Informatika / Teknologi Informasi  
**Institusi:** Politeknik Negeri Malang  

---

## 1. Ringkasan & Tujuan Pembelajaran

Pada praktikum Minggu 12 ini, mahasiswa mempraktikkan **pengujian otomatis dan jaminan kualitas (*Testing & Quality Assurance*)** pada aplikasi Flutter **Campus Notify**. Fitur yang diuji difokuskan pada fitur utama beserta penambahan modul **Daftar Tugas Mahasiswa (*Tasks*)** agar dapat diuji secara menyeluruh dari logika domain, dependensi asinkron, interaksi widget, hingga alur integrasi end-to-end.

### Tujuan Pembelajaran:
1. Menentukan bagian aplikasi yang perlu diuji dengan **unit test**, **widget test**, atau **integration test**;
2. Menulis pengujian unit untuk aturan bisnis/logika dan **kasus tepi (*edge cases*)** menggunakan pola *Arrange-Act-Assert (AAA)*;
3. Menguji tampilan serta interaksi widget Flutter (validasi input tidak valid, indikator loading, data kosong, pesan error, dan aksi berhasil);
4. Memisahkan dependensi agar kode mudah diuji (*testable*), termasuk penggunaan **Fake Repository** untuk menguji kondisi sukses maupun gagal tanpa akses jaringan nyata;
5. Menjalankan pengujian integrasi dengan `integration_test`, melakukan pengujian regresi, dan mengevaluasi cakupan kode (`flutter test --coverage`).

---

## 2. Strategi Pengujian & Skenario Perilaku Fitur

### A. Pemilihan Jenis Pengujian
| Jenis Pengujian | Yang Diperiksa | Target pada Project `campus_notify` |
| :--- | :--- | :--- |
| **Unit Test** | Satu fungsi, validator, atau layanan terisolasi tanpa merender UI | `isValidTaskTitle`, `validateTaskTitle`, `TaskService` dengan `FakeTaskRepository`, `AiService` |
| **Widget Test** | Tampilan UI, state loading/kosong/error, dan interaksi `enterText`/`tap` | `TasksPage`, `ChatScreen`, `HomePage` |
| **Integration Test** | Alur aplikasi dari awal hingga akhir pada perangkat/emulator | Alur pengguna membuka fitur tugas, validasi input kosong, menambah tugas baru, dan melihatnya di daftar |

### B. Catatan Skenario Perilaku (Minimal 3 Skenario: Sukses, Kasus Tepi, & Kegagalan)
Sesuai langkah 1 pada Praktikum Jobsheet Minggu 12, ditetapkan skenario perilaku yang wajib diuji untuk fitur **Daftar Tugas (`Tasks`)**:
1. **Skenario Sukses (Happy Path):** Pengguna mengetikkan judul tugas yang valid (misal `"Baca materi"`), menekan tombol simpan, tugas tersimpan melalui `TaskRepository`, dan langsung muncul pada daftar tugas di layar.
2. **Skenario Kasus Tepi (Edge Case / Input Tidak Valid):** Pengguna mencoba menyimpan judul kosong (`""`), hanya berisi spasi (`"   "`), atau teks terlalu pendek/panjang melewati batas; validator menolak input dan UI menampilkan pesan peringatan tanpa memanggil repository.
3. **Skenario Kegagalan (Error State):** Ketika `TaskRepository` gagal memuat atau menyimpan data (melempar `Exception`), error tidak boleh berubah diam-diam menjadi daftar kosong; `TaskService` meneruskan error dan UI menampilkan state error beserta opsi coba lagi (*retry*).

---

*(Setiap tahap praktikum pengujian unit, fake repository, widget test, integration test, serta evaluasi cakupan kode akan ditambahkan bertahap pada commit berikutnya.)*
