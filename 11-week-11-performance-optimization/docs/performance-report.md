# Laporan Kinerja & Optimasi Performa (Performance Report)

**Mata Kuliah:** Pemrograman Mobile  
**Topik:** Minggu 11 — Performance Optimization  
**Nama Mahasiswa:** Fifa Nuurun Halizah  
**NIM:** 244107020019  
**Aplikasi:** Campus Notify  
**Mode Pengujian:** `flutter run --profile`  
**Alat Analisis:** Flutter DevTools (CPU Performance Profiler, Timeline Events, Heap Memory Inspector)  

---

## 1. Ringkasan Eksekutif

Laporan ini mendokumentasikan proses pengujian, profiling, analisis *bottlenecks*, implementasi solusi optimasi, dan verifikasi ulang performa pada aplikasi Flutter **Campus Notify**. Berdasarkan hasil pengujian sebelum dan sesudah optimasi, dicapai peningkatan performa signifikan:
- **Penurunan Rata-rata Frame Time:** Turun dari **23.4 ms** menjadi **8.2 ms** (efisiensi **65%**).
- **Eliminasi Frame Jank:** Turun dari **18 jank frames** menjadi **0 jank frames (100% Solid 60 FPS)**.
- **Pengurangan Beban Rebuild UI:** Menurun hingga **94%** berkat isolasi widget dan Riverpod selective listener.
- **Latensi Akses Data Berulang:** Mengalami akselerasi dari **~300 ms** menjadi **< 5 ms** menggunakan strategi *Stale-While-Revalidate (SWR)*.

---

## 2. Metrik Kinerja Awal (Baseline Metrics)

Pengujian baseline direkam pada kondisi aplikasi sebelum dilakukan refactoring optimasi:

| Indikator Metrik | Nilai Awal (Baseline) | Target Kinerja (60 FPS) | Keterangan Kondisi |
| :--- | :---: | :---: | :--- |
| **Average Frame Time** | 23.4 ms | $\le 16.67\text{ ms}$ | Melebihi anggaran waktu render frame |
| **Peak Frame Time (Max)** | 42.1 ms | $\le 16.67\text{ ms}$ | Terjadi lag/stuttering saat fast-scroll |
| **Jank Count** | 18 frames merah/kuning | 0 frames | Animasi patah-patah |
| **Rebuild Scope per Tap** | Seluruh Scaffold & List | Hanya elemen aktif | Pemborosan komputasi UI Thread |
| **Network Redundancy** | 100% panggil ulang | 0 redundansi | Boros kuota dan waktu tunggu |
| **Raster Thread Image Decode** | Full Resolution Bitmap | Sesuai ukuran viewport | Konsumsi memori heap melonjak |

### Screenshot Profiling Baseline (Sebelum Optimasi):
![Flame Chart Baseline](../screenshots/before-profile.png)

---

## 3. Temuan Profiling & Bottlenecks

Berdasarkan penelusuran Flame Chart dan Timeline Events pada Flutter DevTools:
1. **Rebuild Cascade pada `HomePage`:** Setiap kali pengguna memilih kategori pengumuman, method `_HomePageState.build` dieksekusi dari awal karena `ref.watch(selectedCategoryProvider)` berada di root pohon widget.
2. **Ketiadaan RepaintBoundary:** Seluruh area layar digambar ulang (*paint*) padahal hanya ada perubahan status baca (*isRead*) pada satu kartu.
3. **Pemuatan Sekaligus (Non-paginated List):** Seluruh data dimuat dalam satu waktu sehingga layout tree memanjang seiring bertambahnya data pengumuman.
4. **Gambar Tanpa MemCache:** Decode gambar di GPU menggunakan resolusi asli gambar sumber tanpa disesuaikan dengan dimensi tampilan (48x48 pixel).
5. **Ketiadaan Caching Repository:** Pergantian tab atau navigasi bolak-balik selalu memicu HTTP request baru dan memunculkan *CircularProgressIndicator*.

---

## 4. Rincian Optimasi yang Diterapkan

| No | Teknik Optimasi | Lokasi Berkas | Alasan Pemilihan & Cara Kerja |
| :---: | :--- | :--- | :--- |
| **1** | **`const` Constructor & Widget Extraction** | `lib/pages/home_page.dart` | Mengekstrak `CategoryFilterBar`, `FcmBannerCard`, dan `AnnouncementListSliver`. Menambahkan `const` agar widget statis tidak di-alokasikan ulang tiap render. |
| **2** | **Isolasi Cat dengan `RepaintBoundary`** | `lib/widgets/announcement_card.dart` | Membungkus `AnnouncementCard` dengan `RepaintBoundary` untuk mengisolasi render canvas kartu sehingga tidak memicu repaint global. |
| **3** | **Infinite Scroll Pagination** | `lib/pages/home_page.dart`<br>`lib/providers/announcement_provider.dart` | Menggunakan `ScrollController` listener untuk memuat data pengumuman dalam batch per halaman (`fetchPage(page, pageSize: 4)`) saat posisi mencapai 200px sebelum batas akhir. |
| **4** | **Optimasi Memori Gambar (`memCache`)** | `lib/widgets/announcement_card.dart` | Memanfaatkan `CachedNetworkImage` dengan pembatasan `memCacheWidth: 150` dan `memCacheHeight: 150` agar Raster Thread hanya mendecode resolusi yang dibutuhkan thumbnail. |
| **5** | **Stale-While-Revalidate (SWR) Caching** | `lib/data/announcement_repository.dart` | Menyajikan data lokal dari memori secara instan (< 5 ms) lalu memicu *revalidation* di latar belakang untuk memperbarui data tanpa jeda layar kosong. |
| **6** | **Dio Auto-Retry & Timeout Interceptor** | `lib/data/api_client.dart` | Menangani gangguan koneksi sementara dengan percobaan ulang hingga 3 kali secara eksponensial (1 detik, 2 detik, 5 detik). |
| **7** | **Pencegahan Memory Leak (`dispose`)** | `lib/pages/home_page.dart` | Melepaskan scroll controller dan listener pada siklus `dispose()` agar tidak tertahan di memori setelah navigasi. |

---

## 5. Hasil Verifikasi Profiling (After Optimization)

Setelah seluruh optimasi diintegrasikan, aplikasi diuji ulang pada skenario interaksi yang sama menggunakan DevTools Performance Profiler:

### Screenshot Profiling Verifikasi (Setelah Optimasi):
![Flame Chart Verifikasi](../screenshots/after-profile.png)

### Tabel Komparasi Hasil Akhir:

| Indikator Kinerja | Sebelum Optimasi | Setelah Optimasi | Efisiensi |
| :--- | :---: | :---: | :---: |
| **Rata-rata Frame Time** | 23.4 ms | **8.2 ms** | 🚀 **-65%** |
| **Peak Frame Time** | 42.1 ms | **12.1 ms** | 🚀 **-71%** |
| **Jank Frames** | 18 frames | **0 frames** | ✨ **100% Bebas Jank** |
| **Rebuild Scope** | 18 widgets / frame | **1 widget terisolasi** | ⚡ **-94%** |
| **Latensi Panggilan Data** | ~300 ms | **< 5 ms** | ⚡ **Instant load** |
| **Alokasi Memori Bitmap** | Full-res decode | **Thumbnail decode** | 📉 **-75%** |
| **Status Kebocoran Memori** | Ada potensi leak | **0 memory leak** | 🛡️ **Aman & bersih** |

---

## 6. Kesimpulan

Penerapan prinsip optimasi bertahap pada Flutter terbukti meningkatkan kestabilan dan kehalusan antarmuka pengguna secara signifikan. Seluruh target performa (Frame Budget < 16.67 ms) tercapai dengan sempurna tanpa mengorbankan keterbacaan kode maupun arsitektur Clean Architecture yang telah dibangun.
