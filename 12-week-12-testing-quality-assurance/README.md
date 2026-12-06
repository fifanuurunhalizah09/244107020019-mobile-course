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
  5. Tampilan *error state* saat repository melempar exception serta pemulihan melalui tombol `Coba lagi`;
  6. Penandaan status selesai (*checkbox toggle*) dan penerapan `AppTheme.light()` untuk mencegah regresi layout.

---

## 6. Praktikum 4: Pengujian Integrasi, Regresi, dan Cakupan Kode

### A. Pengujian Integrasi (`integration_test/app_test.dart`)
Sesuai bagian **6. Pengujian integrasi dan regresi** dan **7.5 Uji alur utama**:
- Menambahkan `integration_test: sdk: flutter` pada `dev_dependencies` di [pubspec.yaml](pubspec.yaml).
- Membuat skenario end-to-end di [integration_test/app_test.dart](integration_test/app_test.dart) menggunakan `IntegrationTestWidgetsFlutterBinding.ensureInitialized()`:
  1. Menjalankan `app.main()` beserta routing autentikasi `GoRouter` dan tema nyata `AppTheme.light()`;
  2. Login menggunakan akun demo (`test@campus.ac.id` / `123456`) bila diarahkan ke `LoginPage`;
  3. Berpindah ke tab **Tugas** melalui tombol navigasi `Key('nav-tasks')` pada `MainShell`;
  4. Menguji penolakan input kosong pada `TasksPage`;
  5. Mengetikkan judul `"Baca materi"` ke `Key('task-title-field')`, menekan `Key('save-task-button')`, dan memverifikasi tugas tampil pada daftar.

#### Perintah & Kendala Perangkat
- **Perintah target perangkat Android/Desktop:**
  ```bash
  flutter test integration_test/app_test.dart -d <device_id>
  ```
- **Kendala pada lingkungan lokal:** Tidak ada perangkat Android fisik/emulator yang tersambung (`No emulators available`), dan target `-d windows` gagal membangun binary native karena toolchain Visual Studio C++ belum terpasang (`Unable to find suitable Visual Studio toolchain`).
- **Eksekusi terverifikasi dengan `flutter-tester`:**
  ```text
  $ flutter test integration_test/app_test.dart -d flutter-tester
  00:36 +1: All tests passed!
  ```

### B. Pencegahan Regresi (*Regression Fix*)
Saat pengujian integrasi pertama kali dijalankan dengan `CampusNotifyApp` nyata, ditemukan **bug layout** yang sempat lolos di widget test awal (ketika belum memakai `AppTheme.light()`):
- **Temuan Bug:** `BoxConstraints forces an infinite width` pada `FilledButton` (`Key('save-task-button')`) di dalam `Row` pada `TasksPage`, karena `AppTheme.light()` menerapkan `minimumSize: const Size.fromHeight(52)` (`width = double.infinity`).
- **Perbaikan & Pencegahan Regresi:** Mengatur `minimumSize: const Size(96, 54)` pada tombol simpan di [lib/features/tasks/presentation/tasks_page.dart](lib/features/tasks/presentation/tasks_page.dart) serta memperbarui `_buildTestableTasksPage` di [test/tasks_page_test.dart](test/tasks_page_test.dart) agar memakai `theme: AppTheme.light()`.

---

## 7. Hasil Analisis, `flutter test`, Cakupan Kode, & Temuan Terbuka

### A. Hasil Analisis Statis (`flutter analyze`)
```text
$ flutter analyze
Analyzing 12-week-12-testing-quality-assurance...
No issues found!
```

### B. Hasil Pengujian Unit & Widget (`flutter test --coverage`)
Seluruh **32 pengujian** (unit test + widget test fitur tugas, AI service, chat screen, notes usecase, dan performa HomePage) lulus 100%:
```text
$ flutter test --coverage
01:09 +32: All tests passed!
```

### C. Evaluasi Cakupan Kode (*Code Coverage* dari `coverage/lcov.info`)
| Berkas Modul Tugas (`lib/features/tasks/`) | Baris Teruji | Persentase |
| :--- | :---: | :---: |
| `domain/task_validator.dart` | 9 / 9 | **100.0%** |
| `data/task_service.dart` | 10 / 10 | **100.0%** |
| `presentation/tasks_provider.dart` | 20 / 21 | **95.2%** |
| `presentation/tasks_page.dart` | 74 / 80 | **92.5%** |
| `domain/task_item.dart` | 6 / 16 | **37.5%** |
| `data/in_memory_task_repository.dart` | 0 / 21 | **0.0%** *(diuji via `integration_test`)* |
| **Total Keseluruhan Project (`campus_notify`)** | **546 / 1060** | **51.5%** |

### D. Temuan yang Belum Terselesaikan (*Open Findings*)
1. **Eksekusi `integration_test` pada Perangkat/Emulator Nyata:** Belum dijalankan langsung pada emulator/HP Android maupun desktop native Windows karena perangkat/emulator tidak tersedia dan toolchain Visual Studio C++ belum terpasang.
2. **Cakupan Halaman Sekunder Project Lama:** Total cakupan keseluruhan masih `51.5%` karena beberapa berkas dari modul minggu sebelumnya (`login_page.dart`, `profile_page.dart`, `debug_fcm_page.dart`, dan `in_memory_task_repository.dart`) belum memiliki suite unit/widget test tersendiri.

---

## 8. Refleksi Pembelajaran

### 1. Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?
> **Jawaban:**  
> Pertama, **bug layout constraint `BoxConstraints forces an infinite width`** pada `FilledButton` di dalam `Row` saat aplikasi menggunakan tema global `AppTheme.light()`. Bug ini tidak muncul jika hanya dilihat sepintas tanpa tema atau saat halaman lain dibuka. Kedua, **bug penerusan kegagalan asinkron dan input kasus tepi**, seperti `createTask` yang menerima judul hanya spasi (`"   "`) atau kurang dari 3 karakter, serta risiko error jaringan pada repository berubah diam-diam menjadi daftar kosong (`[]`) yang mengecoh pengguna.

### 2. Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?
> **Jawaban:**  
> Bagian yang perlu diganti dengan *fake* adalah **lapisan sumber data / repository (`TaskRepository` digantikan dengan `FakeTaskRepository`)** serta klien jaringan eksternal (`http.Client` / Firebase pada pengujian terdahulu). Dengan `FakeTaskRepository`, pengujian tidak bergantung pada koneksi internet, kondisi server, atau data bersama yang berubah-ubah, serta memungkinkan kita mensimulasikan skenario sukses, data kosong, loading tertunda (`Completer`), hingga kegagalan (`Exception`) secara deterministik dan cepat.

### 3. Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?
> **Jawaban:**  
> **Pengujian widget** (`tasks_page_test.dart`) memverifikasi satu halaman (`TasksPage`) secara terisolasi, sangat cepat, dan mudah menyuntikkan berbagai skenario ekstrem (seperti loading tertunda, daftar kosong, error + retry, dan validasi) melalui override `FakeTaskRepository`. Sementara itu, **pengujian integrasi** (`integration_test/app_test.dart`) menjalankan `app.main()` secara utuh termasuk `GoRouter`, alur login, `MainShell`, `InMemoryTaskRepository`, dan tema aplikasi nyata (`AppTheme.light()`). Pengujian integrasi membuktikan bahwa komponen-komponen yang sudah lulus di widget test tetap bekerja selaras saat dirangkai—terbukti dari terungkapnya bug *infinite width* akibat konflik `AppTheme` dengan layout `TasksPage`.

---

## 9. Cara Menjalankan Pengujian

```bash
cd 12-week-12-testing-quality-assurance
flutter pub get
flutter analyze
flutter test --coverage
flutter test integration_test/app_test.dart -d flutter-tester
# Atau bila perangkat/emulator Android terhubung:
# flutter test integration_test/app_test.dart -d <device_id>
```
