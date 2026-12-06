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

*(Tahap praktikum pembuatan workflow CI, pemeriksaan lokal, build APK/AAB, versioning, dan evaluasi pipeline akan ditambahkan bertahap pada commit berikutnya.)*
