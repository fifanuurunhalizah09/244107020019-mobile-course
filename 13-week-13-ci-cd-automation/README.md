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

*(Tahap pengaturan semantic versioning, secrets, evaluasi pipeline, dan refleksi akan dilanjutkan pada commit berikutnya.)*
