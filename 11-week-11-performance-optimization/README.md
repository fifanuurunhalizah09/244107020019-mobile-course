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

*(Dokumentasi dan laporan hasil praktikum akan diperbarui secara bertahap pada setiap langkah praktikum)*
