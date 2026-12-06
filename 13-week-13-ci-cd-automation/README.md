# Laporan Praktikum Minggu 13: Otomatisasi CI/CD (CI/CD Automation)

**Nama:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Mata Kuliah:** Pemrograman Mobile  
**Program Studi / Jurusan:** D-IV Teknik Informatika / Teknologi Informasi  
**Institusi:** Politeknik Negeri Malang  

---

## 1. Ringkasan & Tujuan Pembelajaran

Pada praktikum Minggu 13 ini, mahasiswa menyiapkan **pipeline CI/CD (*Continuous Integration / Continuous Delivery*)** untuk menjalankan pemeriksaan format, analisis statis, pengujian otomatis, serta *build* artefak Android Flutter secara konsisten menggunakan **GitHub Actions**.

### Tujuan Pembelajaran:
1. Menjelaskan alur CI/CD dari *commit* hingga artefak aplikasi;
2. Membuat *workflow* GitHub Actions untuk format (`dart format`), analisis (`flutter analyze`), test (`flutter test`), dan *build* Android (`APK`/`AAB`);
3. Menyimpan APK dan AAB sebagai artefak yang dapat ditinjau pada tab **Actions**;
4. Menerapkan *semantic versioning* (`pubspec.yaml` + Git tag) dan memahami batasan penyimpanan *secret* (termasuk perbedaan *secret* vs `--dart-define`).

---

## 2. Konsep CI/CD, Event, dan Permission

### A. Alur Kerja CI/CD pada Flutter
**Continuous Integration (CI)** menjalankan pemeriksaan otomatis saat perubahan diajukan (*pull request*) atau di-push ke branch utama. **Continuous Delivery/Deployment (CD)** mengotomatiskan penyiapan artefak siap rilis:
1. *Commit* atau *pull request* memicu *workflow*.
2. *Runner* (`ubuntu-latest`) mengambil *source code* dan menyiapkan lingkungan Flutter (`stable`).
3. Format kode, analisis statis, dan pengujian unit/widget dijalankan otomatis.
4. Jika seluruh pemeriksaan lulus, aplikasi dibangun menjadi APK & AAB dan disimpan sebagai artefak rilis internal.

### B. Event Pemicu & Prinsip Minimum Permission
- `pull_request` (target `main`): memeriksa perubahan sebelum *merge* agar kode rusak tidak masuk ke branch utama.
- `push` (target `main`): memastikan branch utama tetap terverifikasi setelah perubahan masuk.
- `workflow_dispatch`: memungkinkan pemantauan atau eksekusi manual dari tab **Actions**.
- **Minimum Permission (`contents: read`):** *Job* CI hanya membaca kode sumber, sehingga tidak diberi izin tulis tanpa kebutuhan eksplisit. Selain itu, *pull request* dari fork tidak mendapat akses ke **GitHub Secrets** repository.

---

## 3. Praktikum 1: Membuat Workflow CI Flutter & Pemeriksaan Lokal

Sesuai bagian **3. Membuat workflow CI Flutter**:
- Menambahkan berkas *workflow* pada [13-week-13-ci-cd-automation/.github/workflows/flutter-ci.yml](.github/workflows/flutter-ci.yml) serta di root repository (`/.github/workflows/flutter-ci.yml` dengan `working-directory: 13-week-13-ci-cd-automation`) agar *pipeline* otomatis terpicu di GitHub Actions saat `push` maupun `pull_request` ke branch `main`.
- *Workflow* `Flutter CI` memiliki *job* `test-and-build` di runner `ubuntu-latest` dengan langkah:
  1. `actions/checkout@v4` dan `subosito/flutter-action@v2` (`channel: stable`);
  2. `flutter pub get`;
  3. `dart format --output=none --set-exit-if-changed .`;
  4. `flutter analyze --fatal-infos`;
  5. `flutter test --coverage`.
- **Pemeriksaan Lokal:**
  - Saat menjalankan `dart format --output=none --set-exit-if-changed .` pertama kali sebelum *push*, ditemukan **14 file Dart** dari 46 file yang belum mengikuti aturan format Dart.
  - Setelah menjalankan `dart format .` dan meninjau perubahannya, pemeriksaan ulang `dart format --output=none --set-exit-if-changed .` lulus bersih (`46 files, 0 changed`), `flutter analyze --fatal-infos` lulus (`No issues found!`), dan `flutter test --coverage` lulus (`32/32 passed`).

---

## 4. Praktikum 2: Membangun dan Menyimpan Artefak APK/AAB

Sesuai bagian **4. Membangun dan menyimpan APK/AAB**:
- Menambahkan langkah *build* setelah seluruh pemeriksaan dan test lulus pada *job* `test-and-build`:
  1. `flutter build apk --release` $\rightarrow$ menghasilkan `build/app/outputs/flutter-apk/app-release.apk` (untuk instalasi dan uji internal);
  2. `flutter build appbundle --release` $\rightarrow$ menghasilkan `build/app/outputs/bundle/release/app-release.aab` (untuk distribusi Google Play);
  3. `actions/upload-artifact@v4` dengan `name: android-builds`, `if-no-files-found: error`, dan `retention-days: 7`.
- **Verifikasi Build Lokal:**
  - `flutter build apk --release` $\rightarrow$ `√ Built build\app\outputs\flutter-apk\app-release.apk (52.7MB)`
  - `flutter build appbundle --release` $\rightarrow$ `√ Built build\app\outputs\bundle\release\app-release.aab (51.7MB)`
- **Catatan Keamanan Signing:** Konfigurasi `buildTypes.release` pada [android/app/build.gradle.kts](android/app/build.gradle.kts) saat ini masih memakai `signingConfigs.getByName("debug")` untuk uji *build* CI internal. *Workflow* ini belum mengunggah ke Play Store dan belum memakai *release keystore* produksi.

---

## 5. Praktikum 3: Versi, Secrets, dan Keamanan

### A. Semantic Versioning & Rencana Versi Berikutnya
- Versi pada [pubspec.yaml](pubspec.yaml) dinaikkan dari `1.0.0+1` menjadi **`1.1.0+2`** (`versionName = 1.1.0`, `buildNumber = 2`), mengikuti konvensi *Semantic Versioning* (`MAJOR.MINOR.PATCH+BUILD_NUMBER`).
- **Rencana Versi Berikutnya:** **`1.2.0+3`** (penambahan fitur kompatibel berikutnya + kenaikan *build number* untuk unggahan baru) dengan penandaan Git tag `v1.1.0` / `v1.2.0` hanya pada commit yang lulus seluruh pemeriksaan CI.

### B. Rahasia, `--dart-define`, dan Risiko Keamanan yang Masih Perlu Ditangani
- Konfigurasi publik non-rahasia (`APP_ENV`, `API_BASE_URL`) dipisahkan ke [lib/config/app_config.dart](lib/config/app_config.dart) menggunakan `String.fromEnvironment` dan diuji pada [test/app_config_test.dart](test/app_config_test.dart).
- **Batasan Keamanan:** Nilai `--dart-define` dikompilasi ke dalam biner klien dan dapat diekstrak kembali, sehingga **bukan tempat menyimpan secret**. Token privat, kredensial, dan *keystore* produksi wajib disimpan di **GitHub Actions Secrets** serta tidak pernah dicetak ke log.
- **Risiko Keamanan yang Masih Perlu Ditangani:**
  1. `android/app/build.gradle.kts` pada `buildTypes.release` masih menggunakan `signingConfigs.getByName("debug")`; sebelum rilis publik/Play Store, signing harus diganti ke *release keystore* yang disuntikkan melalui GitHub Secrets khusus workflow rilis (bukan workflow *pull request*).
  2. File `android/app/google-services.json` proyek praktikum tidak boleh diganti dengan kredensial produksi tanpa perlindungan akses dan *API key restriction*.

---

## 6. Hasil Pemeriksaan Pipeline & Bukti Commit

### A. Pemeriksaan yang Dijalankan (Selaras dengan `.github/workflows/flutter-ci.yml`)
Seluruh perintah pipeline telah diverifikasi secara lokal pada folder `13-week-13-ci-cd-automation`:
1. `flutter pub get` $\rightarrow$ **Berhasil (Exit code 0)**
2. `dart format --output=none --set-exit-if-changed .` $\rightarrow$ **`Formatted 48 files (0 changed)` (Exit code 0)**
3. `flutter analyze --fatal-infos` $\rightarrow$ **`No issues found!`**
4. `flutter test --coverage` $\rightarrow$ **`33/33 All tests passed!`** (Total cakupan: `546/1064` baris atau `51.3%`)
5. `flutter build apk --release` $\rightarrow$ **`√ Built build\app\outputs\flutter-apk\app-release.apk (52.7MB)`**
6. `flutter build appbundle --release` $\rightarrow$ **`√ Built build\app\outputs\bundle\release\app-release.aab (51.7MB)`**

### B. Riwayat Commit Bertahap & Eksekusi GitHub Actions
- Pekerjaan disusun bertahap melalui commit lokal berbahasa Indonesia:
  - `chore(week-13): inisialisasi proyek dasar untuk praktikum otomatisasi CI/CD` (`d01a935`)
  - `ci(week-13): tambah workflow GitHub Actions untuk format, analisis, dan test` (`4e02169`)
  - `style(week-13): rapikan format 14 file Dart agar lolos pemeriksaan CI` (`695ac68`)
  - `ci(week-13): tambah langkah build APK, AAB, dan unggah artefak pada workflow` (`c11aeac`)
  - `feat(week-13): terapkan semantic versioning dan konfigurasi publik aman` (`c321703`)
- Setelah dijalankan `git push origin main` (atau dibuat *pull request* ke `main`), workflow **Flutter CI** pada tab **Actions** GitHub otomatis menjalankan langkah-langkah di atas dan mengunggah artefak `android-builds` (berisi APK & AAB dengan retensi 7 hari).

---

## 7. Refleksi Pembelajaran

### 1. Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?
> **Jawaban:**  
> Pemeriksaan CI (`dart format --output=none --set-exit-if-changed .`) langsung mendeteksi **14 dari 46 file Dart** yang belum konsisten formatnya sebelum perubahan di-*merge*. Selain itu, langkah `flutter analyze --fatal-infos` dan `flutter test --coverage` otomatis mendeteksi potensi peringatan lint, regresi logika validasi, serta kegagalan layout sebelum kode masuk ke branch `main`.

### 2. Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?
> **Jawaban:**  
> Untuk menyelidiki build yang gagal di CI, dibutuhkan:
> 1. **Nama *step* yang gagal dan *exit code*** pada log GitHub Actions (apakah gagal di `format`, `analyze`, `test`, atau `build apk`/`appbundle`);
> 2. **Pesan error dan *stack trace* lengkap** dari log step tersebut (termasuk nama file, baris, dan kasus test yang gagal);
> 3. **Hash *commit* / branch pemicu serta versi toolchain** (`channel: stable` Flutter, Gradle/AGP, dan dependensi `pubspec.lock`) agar kegagalan bisa direproduksi secara lokal.

### 3. Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?
> **Jawaban:**  
> Meskipun *pipeline* CI lulus hijau dan artefak APK/AAB berhasil dibangun, beberapa hal tetap membutuhkan peninjauan dan persetujuan manual sebelum rilis ke pengguna:
> 1. **Konfigurasi *release signing* & perlindungan *keystore* produksi** (memastikan tidak memakai *debug signing*);
> 2. **Audit izin aplikasi (`AndroidManifest.xml`), *privacy policy*, dan *secret*** agar tidak ada kredensial terbawa ke biner;
> 3. **Pengujian manual pada perangkat fisik nyata** (termasuk alur notifikasi FCM, kamera/jaringan nyata, dan tampilan UI lintas ukuran layar) serta persetujuan rilis di Google Play Console.

---

## 8. Cara Menjalankan Pemeriksaan Lokal & Push ke GitHub

```bash
cd 13-week-13-ci-cd-automation
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test --coverage
flutter build apk --release
flutter build appbundle --release
```

Untuk memicu GitHub Actions pada repository:
```bash
git push origin main
```
