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

## 3. Praktikum 1: Pengujian Unit dan Kasus Tepi (*Edge Cases*)

Sesuai bagian **3. Pengujian unit dan kasus tepi** dan **7.2 Uji logika**:
- Dibuat modul validasi domain murni di [lib/features/tasks/domain/task_validator.dart](lib/features/tasks/domain/task_validator.dart) (`isValidTaskTitle` dan `validateTaskTitle`) serta entitas `TaskItem` di [lib/features/tasks/domain/task_item.dart](lib/features/tasks/domain/task_item.dart).
- Pengujian unit ditulis pada [test/is_valid_task_title_test.dart](test/is_valid_task_title_test.dart) menggunakan `group(...)` dan pola **Arrange-Act-Assert (AAA)** untuk menguji:
  - Input teks valid dan teks dengan spasi di awal/akhir;
  - Input kosong (`""`), spasi saja (`"   "`), serta tab/newline;
  - Kasus tepi batas panjang minimum (`2` vs `3` karakter) dan maksimum (`100` vs `101` karakter).

---

## 4. Praktikum 2: Pengujian Kode Asinkron & Dependensi (`FakeTaskRepository`)

Sesuai bagian **4. Menguji kode asinkron dan dependensi** dan **7.3 Uji dependensi**:
- Kontrak sumber data dipisahkan ke `abstract interface class TaskRepository` pada [lib/features/tasks/domain/task_repository.dart](lib/features/tasks/domain/task_repository.dart).
- Logika layanan `TaskService` di [lib/features/tasks/data/task_service.dart](lib/features/tasks/data/task_service.dart) hanya bergantung pada kontrak `TaskRepository` (bukan implementasi konkret atau HTTP langsung).
- Implementasi aplikasi nyata menggunakan [lib/features/tasks/data/in_memory_task_repository.dart](lib/features/tasks/data/in_memory_task_repository.dart), sedangkan pengujian unit di [test/task_service_test.dart](test/task_service_test.dart) menggunakan `FakeTaskRepository` untuk menguji:
  - Pengambilan data sukses (`loadTasks`);
  - Penerusan kegagalan (`Exception`) sehingga error tidak berubah diam-diam menjadi daftar kosong;
  - Pembersihan whitespace (`trim()`) saat `createTask` sukses serta pencegahan pemanggilan repository saat input tidak valid;
  - Perubahan status selesai pada `toggleTask`.

---

## 5. Praktikum 3: Fitur UI Tugas & Pengujian Widget (`TasksPage`)

Sesuai bagian **5. Pengujian widget** dan **7.4 Uji UI**:
- Dibangun halaman interaktif `TasksPage` di [lib/features/tasks/presentation/tasks_page.dart](lib/features/tasks/presentation/tasks_page.dart) dengan state Riverpod di [lib/features/tasks/presentation/tasks_provider.dart](lib/features/tasks/presentation/tasks_provider.dart), serta diintegrasikan ke rute `/tasks` pada [lib/routes.dart](lib/routes.dart), [lib/pages/main_shell.dart](lib/pages/main_shell.dart), dan [lib/main.dart](lib/main.dart).
- Kontrol penting diberi `Key` eksplisit (`task-title-field`, `save-task-button`, `tasks-loading`, `tasks-empty`, `tasks-error`, `tasks-retry-button`) untuk keandalan pencarian widget.
- Pengujian widget pada [test/tasks_page_test.dart](test/tasks_page_test.dart) menguji seluruh kondisi penting tanpa jeda tetap `Future.delayed`:
  1. Indikator loading menggunakan `Completer` hingga data selesai dimuat;
  2. Tampilan *empty state* saat daftar tugas masih kosong;
  3. Penolakan masukan tidak valid (judul kosong dan judul < 3 karakter) beserta pesan validasinya;
  4. Penambahan tugas baru (`enterText` + `tap` + `pumpAndSettle`) hingga item muncul di daftar;
  5. Tampilan *error state* saat repository melempar exception serta pemulihan melalui tombol `Coba lagi`.

---

*(Tahap praktikum pengujian integrasi, regresi, dan evaluasi cakupan kode akan dilanjutkan pada commit final.)*
