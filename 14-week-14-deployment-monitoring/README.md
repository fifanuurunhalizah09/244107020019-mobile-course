# Laporan Praktikum Minggu 14: Deployment, Rilis Beta, & Monitoring

**Nama:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Kelas:** TI-3E  
---

## 1. Ringkasan & Tujuan Pembelajaran

Pada praktikum Minggu 14 ini, mahasiswa melanjutkan *pipeline* CI/CD dari Minggu 13 untuk menyiapkan **kandidat rilis beta terbatas**, mendokumentasikan alur **distribusi internal**, mengonfigurasi **Firebase Crashlytics & Analytics** (secara non-sensitif), serta menyusun **laporan rilis (`docs/release-report.md`)** berdasarkan bukti pengujian dan sinyal pemantauan.

### Tujuan Pembelajaran:
1. Menjelaskan alur kandidat rilis hingga pengujian beta terbatas;
2. Menyiapkan versi aplikasi dan Android App Bundle (AAB) untuk pengujian internal;
3. Mengonfigurasi Firebase Crashlytics dan Analytics untuk pemantauan crash dan penggunaan fitur non-sensitif;
4. Meninjau sinyal rilis dan menentukan tindak lanjut (*lanjut* atau *tahan/rollback*) berdasarkan bukti;
5. Menggunakan AI secara bertanggung jawab saat menganalisis log yang sudah disamarkan (*sanitized*).

---

## 2. Alur Rilis Beta dan Track Pengujian

### A. Dari CI ke Rilis Beta
1. Pastikan *commit* kandidat rilis lulus format, analisis statis, dan seluruh test.
2. Naikkan nomor *build* pada `pubspec.yaml`, lalu bangun AAB *release*.
3. Unggah AAB ke *track* pengujian internal (Google Play Console **Internal testing**) atau alternatif privat (**Firebase App Distribution**) dan undang *tester*.
4. Kumpulkan laporan *tester*, data *crash*, serta event penggunaan fitur yang relevan.
5. Reproduksi masalah, perbaiki, lalu putuskan apakah rilis dilanjutkan atau ditahan.

### B. Prinsip Keamanan & Privasi Rilis
- Distribusi internal tetap merupakan rilis aplikasi: hanya bagikan ke *tester* yang diundang, lindungi *signing key*, dan jangan memakai data produksi.
- Jangan mengirim kredensial, token, email, NIK, atau isi formulir pribadi ke Crashlytics, Analytics, maupun AI saat menganalisis log.

---

## 3. Praktikum 1: Menyiapkan Kandidat Rilis & Build AAB

Sesuai bagian **3. Menyiapkan kandidat rilis**:
- Versi pada [pubspec.yaml](pubspec.yaml) dinaikkan dari `1.1.0+2` menjadi **`1.2.0+3`** (`versionName = 1.2.0`, `buildNumber = 3`) sebagai kandidat rilis beta.
- Seluruh pemeriksaan prarilis berhasil dijalankan pada kandidat `1.2.0+3`:
  - `flutter pub get` $\rightarrow$ **Berhasil (Exit code 0)**
  - `dart format --output=none --set-exit-if-changed .` $\rightarrow$ **`Formatted 48 files (0 changed)`**
  - `flutter analyze --fatal-infos` $\rightarrow$ **`No issues found!`**
  - `flutter test` $\rightarrow$ **`33/33 All tests passed!`**
  - `flutter build appbundle --release` $\rightarrow$ **`√ Built build\app\outputs\bundle\release\app-release.aab (51.7MB)`**
- **Catatan Signing:** Saat ini `buildTypes.release` pada [android/app/build.gradle.kts](android/app/build.gradle.kts) masih menggunakan `signingConfigs.getByName("debug")` untuk uji *build* lokal/internal, sehingga belum siap diunggah ke produksi Google Play sebelum diganti dengan *release keystore* resmi.

---

*(Tahap konfigurasi Firebase Crashlytics & Analytics, penyusunan `docs/release-report.md`, dan refleksi akan dilanjutkan pada commit berikutnya.)*
