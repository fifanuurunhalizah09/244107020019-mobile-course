# Laporan Rilis Beta & Monitoring (`Release Report`)

**Aplikasi:** Campus Notify (`com.example.campus_notify`)  
**Versi / Build Number:** `1.2.0+3` (`versionName = 1.2.0`, `versionCode = 3`)  
**Commit Kandidat Rilis:** `5928669` (`feat(week-14): integrasikan Firebase Crashlytics, Analytics, dan sanitasi telemetry`)  
**Artefak Build:** `build/app/outputs/bundle/release/app-release.aab` (`53.0 MB`)  
**Tanggal Evaluasi:** 14 Desember 2026  

---

## 1. Hasil Pemeriksaan Prarilis (Lokal)

| Pemeriksaan | Perintah | Hasil Terverifikasi |
| :--- | :--- | :--- |
| Format Kode | `dart format --output=none --set-exit-if-changed .` | **Lulus** (`Formatted 50 files, 0 changed`) |
| Analisis Statis | `flutter analyze --fatal-infos` | **Lulus** (`No issues found!`) |
| Suite Pengujian | `flutter test` | **Lulus** (`38/38 All tests passed!`) |
| Build AAB Release | `flutter build appbundle --release` | **Lulus** (`app-release.aab`, `53.0 MB`) |

---

## 2. Status Distribusi Internal & Keterbatasan Layanan

- **Jalur Distribusi Target:** Google Play Console (*Internal testing*) atau alternatif privat *Firebase App Distribution*.
- **Status Eksekusi & Keterbatasan:** Pada lingkungan praktikum ini, akses akun Google Play Console berbayar, Firebase CLI terautentikasi, serta perangkat Android fisik untuk instalasi beta belum tersedia. Sesuai pedoman praktikum, **tidak dibuat bukti tangkapan layar dashboard atau distribusi fiktif**.
- **Demonstrasi Alternatif yang Diverifikasi:**
  - Kompilasi penuh *Android App Bundle* (`flutter build appbundle --release`) berhasil menghasilkan `app-release.aab` dengan dependensi `firebase_crashlytics: ^4.3.10` dan `firebase_analytics: ^11.6.0` terpasang.
  - Kontrak `TelemetryService` & `TelemetrySink` diverifikasi melalui 5 pengujian unit terisolasi pada `test/telemetry_service_test.dart`.

---

## 3. Dokumentasi Telemetry (Crashlytics & Analytics)

| Jenis Telemetry | Nama / Handler | Parameter / Konteks | Tujuan Evaluasi |
| :--- | :--- | :--- | :--- |
| **Crash Fatal** | `FlutterError.onError` & `PlatformDispatcher.instance.onError` | Stack trace & versi build (`1.2.0+3`) | Menangkap error fatal Flutter dan asinkron setelah `Firebase.initializeApp()` |
| **Error Non-Fatal** | `TelemetryService.recordNonFatalError` | `reason`, `exception` *(ter-sanitasi)* | Menguji pengiriman error terkendali tanpa menghentikan aplikasi |
| **Event Analytics** | `beta_feedback_sent` | `screen_name`: `'home'` / `'profile'` | Mengukur keterlibatan *tester* saat menekan **"Kirim Telemetry Beta"** tanpa mengirim PII |

---

## 4. Temuan, Dampak, & Keputusan Rilis

| Aspek | Rincian |
| :--- | :--- |
| **Temuan Teknis** | 1. `buildTypes.release` pada `android/app/build.gradle.kts` masih memakai `signingConfigs.getByName("debug")`.<br>2. Saat menjalankan `flutter analyze --fatal-infos` pada integrasi awal `TelemetryService`, ditemukan import `dart:ui` yang tidak perlu (`unnecessary_import`). |
| **Dampak** | Import berlebih berhasil dibersihkan sebelum build. Namun, penggunaan *debug signing* membuat AAB belum dapat diterima Google Play untuk rilis publik/produksi. |
| **Keputusan Rilis** | **TAHAN Rilis Publik / LANJUT Terbatas ke Uji Internal Lokal** setelah *release signing keystore* disiapkan. |
| **Langkah Berikutnya** | 1. Konfigurasikan *release keystore* di luar repository (via GitHub Secrets / `key.properties` lokal yang di-gitignore).<br>2. Unggah `app-release.aab` ke *Internal testing* atau Firebase App Distribution.<br>3. Jalankan skenario uji pada perangkat Android nyata dan verifikasi munculnya event `beta_feedback_sent` serta laporan non-fatal di dashboard Firebase. |

---

## 5. Catatan Penggunaan AI & Sanitasi Log

Saat menggunakan AI untuk membantu menganalisis log error, seluruh informasi sensitif wajib disamarkan terlebih dahulu menggunakan `TelemetryService.sanitizeLogContext()`:

- **Contoh Konteks Log Sebelum Sanitasi (Dilarang Dikirim ke AI):**
  `[AuthError] Gagal muat profil user@campus.ac.id dengan token Bearer eyJhbGci... dan NIK 3507123456789012`
- **Konteks Log Sesudah Sanitasi (Aman untuk Analisis AI):**
  `[AuthError] Gagal muat profil [REDACTED_EMAIL] dengan token Bearer [REDACTED_TOKEN] dan NIK [REDACTED_NIK]`
- **Cara Verifikasi Saran AI:**
  1. Meminta AI menyertakan **hipotesis akar masalah** dan **langkah reproduksi**;
  2. Memverifikasi API/method yang disarankan langsung pada kode sumber (`lib/monitoring/telemetry_service.dart`);
  3. Membuktikan perbaikan dengan `flutter analyze --fatal-infos` dan unit test (`test/telemetry_service_test.dart`).
