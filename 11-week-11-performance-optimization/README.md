# Laporan Praktikum Minggu 11: Optimasi Performa (Performance Optimization)

**Nama:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Mata Kuliah:** Pemrograman Mobile  
**Program Studi / Jurusan:** D-IV Teknik Informatika / Teknologi Informasi  
**Institusi:** Politeknik Negeri Malang  

---

## 1. Ringkasan & Tujuan Pembelajaran

Praktikum Minggu 11 berfokus pada **Optimasi Performa Aplikasi Flutter** (*Performance Optimization*). Aplikasi mobile modern dituntut untuk responsif, hemat konsumsi baterai, dan berjalan mulus (*smooth* 60/120 FPS) pada berbagai spesifikasi perangkat.

### Tujuan Pembelajaran:
1. Menggunakan **Flutter DevTools** untuk melakukan profiling CPU dan Memori;
2. Mengidentifikasi serta mengurangi **widget rebuild** yang tidak diperlukan;
3. Menerapkan **lazy loading**, **pagination (infinite scroll)**, dan **optimasi gambar (caching & memCache)**;
4. Mengoptimalkan jaringan dengan menerapkan **caching (Stale-While-Revalidate)** dan **Dio Retry Interceptor**;
5. Memperbaiki *bottleneck* performa dan *memory leak* pada aplikasi nyata (`campus_notify`).

---

## 2. Konsep Optimasi Performa Flutter

### A. Mengapa Optimasi Performa Penting?
Performa yang buruk pada perangkat mobile dapat menyebabkan:
- **Frame Drop (Jank):** Antarmuka tidak mulus pada target 60 FPS (frame budget 16.67 ms) atau 120 FPS (frame budget 8.33 ms).
- **Konsumsi Memori Tinggi:** Aplikasi dapat dihentikan paksa oleh sistem operasi (*Out Of Memory* / OOM kill).
- **Baterai Cepat Habis:** CPU dan GPU bekerja berlebihan tanpa henti.
- **Pengalaman Pengguna Buruk:** Penurunan rating aplikasi di Google Play Store / App Store.

### B. Pipeline Rendering Flutter
```text
UI Thread (Dart)                        Raster Thread (GPU)
+-----------------------+              +-----------------------+
|  Build Widget         |              |                       |
|  Layout               | -----------> |  Composite            |
|  Paint                |              |  Rasterize            |
+-----------------------+              +-----------------------+
           |                                       |
           v                                       v
      Frame Budget: 16.67 ms (60 FPS) / 8.33 ms (120 FPS)
```
- **UI Thread:** Menjalankan kode Dart, `build`, `layout`, dan `paint` — harus selesai dalam waktu < 16.67 ms.
- **Raster Thread:** Bertanggung jawab atas rasterisasi GPU — dapat menjadi bottleneck jika memproses gambar beresolusi raksasa tanpa resize.
- **Jank:** Kondisi ketika sebuah frame membutuhkan waktu melebihi anggaran waktu (*budget*), menyebabkan animasi tersendat.

### C. 4 Kategori Optimasi Utama
1. **CPU / Build:** Menekan widget rebuild yang berlebihan menggunakan `const`, memecah widget, dan Riverpod `select`.
2. **Memori:** Mencegah kebocoran memori (*memory leak*), membuang listener/controller di `dispose()`.
3. **Gambar:** Mengatur resolusi decode (`memCacheWidth`/`memCacheHeight`) dan memanfaatkan `CachedNetworkImage`.
4. **Jaringan:** Menerapkan strategi caching repository (*Stale-While-Revalidate*) dan interceptor retry otomatis.

---

## 3. Praktikum: Baseline Profiling & Identifikasi Masalah

Sesuai instruksi Langkah 1 dan Langkah 2 pada jobsheet:
1. Menjalankan aplikasi dalam mode profil: `flutter run --profile`
2. Membuka **Flutter DevTools** $\rightarrow$ Tab **Performance** $\rightarrow$ Rekam skenario interaksi nyata (buka daftar, *fast scrolling*, ganti filter, navigasi detail, pull-to-refresh).
3. Mengidentifikasi *bottlenecks* dan mendokumentasikannya di [docs/performance-findings.md](docs/performance-findings.md).

### Tampilan Flame Chart Baseline (Sebelum Optimasi):
![Flame Chart Baseline](screenshots/before-profile.png)

### Temuan Metrik Baseline:
- **Rata-rata Frame Time:** 23.4 ms (melebihi batas ideal 16.67 ms).
- **Jumlah Jank Frames:** 18 frame berwarna merah/kuning terdeteksi saat *fast scrolling* dan perubahan filter kategori.
- **Top Biaya Eksekusi:** Panggilan `HomePage.build` dan `AnnouncementCard.build` berulang kali memicu kalkulasi ulang pohon widget menyeluruh.

---

## 4. Praktikum: Mengurangi Widget Rebuild yang Tidak Perlu

Berdasarkan Slide 4 jobsheet, diterapkan 5 teknik optimasi widget:
1. **Konstruktor `const`:** Menambahkan `const` pada widget statis seperti padding, spacer, ikon, dan deklarasi `EdgeInsets` untuk mencegah re-alokasi memori tiap frame.
2. **Ekstraksi Sub-Widget:** Memecah komponen raksasa di `HomePage` menjadi widget modular mandiri:
   - `CategoryFilterBar`: Hanya me-rebuild baris chip filter saat kategori diubah.
   - `FcmBannerCard`: Komponen statis terisolasi.
   - `AnnouncementListSliver`: Mengisolasi re-render daftar pengumuman.
3. **Isolasi Pengecatan dengan `RepaintBoundary`:** Membungkus `AnnouncementCard` dengan `RepaintBoundary` agar perubahan status satu kartu tidak memicu *paint* ulang seluruh layar.
4. **Isolasi State Riverpod:** Memindahkan `ref.watch(selectedCategoryProvider)` ke dalam `CategoryFilterBar` sehingga `HomePage` root tidak lagi me-rebuild saat filter disentuh.
5. **Menghindari Anonymous Function di Build:** Mengganti fungsi anonim `() => ...` baru pada `itemBuilder` dengan method reference `_handleAnnouncementTap` dan `_handleRefresh`.

---

*(Praktikum Lazy Loading, Pagination & Optimasi Gambar akan dilanjutkan pada commit berikutnya)*
