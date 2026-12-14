# Laporan Praktikum Minggu 14: Deployment, Rilis Beta, & Monitoring

**Nama:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Mata Kuliah:** Pemrograman Mobile  
**Program Studi / Jurusan:** D-IV Teknik Informatika / Teknologi Informasi  
**Institusi:** Politeknik Negeri Malang  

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

*(Tahap praktikum penyiapan kandidat rilis, konfigurasi Crashlytics/Analytics, penyusunan `docs/release-report.md`, dan refleksi akan ditambahkan bertahap pada commit berikutnya.)*
