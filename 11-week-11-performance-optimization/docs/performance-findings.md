# Dokumen Temuan Profiling Awal (Baseline Performance Findings)

**Proyek:** Campus Notify (`11-week-11-performance-optimization`)  
**Tanggal Pengujian:** 26 November 2026  
**Penguji:** Fifa Nuurun Halizah (244107020019)  
**Mode Eksekusi:** `flutter run --profile`  
**Tool Analisis:** Flutter DevTools (Tab Performance & Tab Memory)  

---

## 1. Skenario Uji Profiling Baseline

Pengujian baseline performa dilakukan dengan merekam timeline aktivitas aplikasi pada skenario nyata:
1. Membuka aplikasi (`HomePage`) berisi daftar pengumuman;
2. Melakukan *fast scrolling* (gulir cepat) naik dan turun pada daftar;
3. Mengganti-ganti filter kategori pengumuman (*Semua*, *Akademik*, *Umum*, *Event*);
4. Melakukan navigasi bolak-balik: Buka detail pengumuman (`/pengumuman/:id`), tekan tombol kembali, ulangi 5 kali;
5. Melakukan gestur *Pull-to-Refresh*.

---

## 2. Metrik Kinerja Awal (Baseline Metrics)

Berdasarkan rekaman Flame Chart pada Flutter DevTools sebelum optimasi:

| Indikator Kinerja | Nilai Terukur (Baseline) | Ambang Batas Ideal (Target 60 FPS) | Status |
| :--- | :---: | :---: | :---: |
| **Rata-rata Frame Time** | **23.4 ms** | $\le 16.67\text{ ms}$ | ⚠️ Lambat (*Over budget*) |
| **Jumlah Jank Frames (Merah/Kuning)** | **18 frames** (dari 120 frames terekam) | 0 frames | ⚠️ Terjadi *stuttering* |
| **Puncak Frame Time Terpanjang** | **42.1 ms** (saat scroll & filter) | $\le 16.67\text{ ms}$ | ❌ *Severe Jank* |
| **Rebuild Count saat Ganti Kategori** | **1 Scafffold + 6 Card + Filter Row** | Hanya widget list & chip aktif | ⚠️ Rebuild menyeluruh |
| **Panggilan API Jaringan Redundan** | **100% request tanpa cache** | 0 request tambahan (Stale-While-Revalidate) | ❌ Boros bandwidth & latensi |
| **Pertumbuhan Alokasi Heap Memori** | **+14.2 MB** setelah 5x navigasi | Stabil ($\pm 0.5\text{ MB}$) | ⚠️ Alokasi menumpuk |

---

## 3. Identifikasi Masalah Utama (Bottlenecks)

Berdasarkan analisis visual Flame Chart dan Timeline Events pada DevTools, diidentifikasi 4 masalah performa utama:

### Masalah 1: Rebuild Widget Berlebih pada `HomePage` & `AnnouncementCard`
- **Gejala pada Flame Chart:** Panggilan fungsi `_HomePageState.build` dan `AnnouncementCard.build` muncul berulang kali di UI Thread setiap kali filter kategori dipilih.
- **Penyebab Utama:**
  1. `HomePage` mendengarkan `selectedCategoryProvider` dan `announcementListProvider` secara global tanpa menggunakan `ref.watch(provider.select(...))`.
  2. Konstruktor widget statis (seperti Card notifikasi, divider, chip) tidak menggunakan kata kunci `const`.
  3. Pemanggilan fungsi *anonymous closure* `() => ...` baru dibuat di dalam method `build` pada setiap frame.
- **Dampak:** Membebani UI Thread hingga 12 ms per frame hanya untuk kalkulasi pohon widget yang sebenarnya tidak berubah.

### Masalah 2: Tidak Ada Repaint Boundary pada Elemen UI Kompleks
- **Gejala pada Timeline:** Fase `paint` memicu pengecatan ulang (*repaint*) seluruh layar ketika hanya ada satu elemen yang mengalami perubahan state (misalnya indikator lingkaran status baca).
- **Penyebab Utama:** Kartu pengumuman (`AnnouncementCard`) tidak dibungkus dengan `RepaintBoundary`.
- **Dampak:** Raster Thread terbebani merasterisasi ulang seluruh canvas tampilan layar.

### Masalah 3: Ketiadaan Mekanisme Caching pada Layer Repository & Network
- **Gejala:** Setiap kali user membuka kembali layar atau menarik *refresh*, aplikasi menunggu `Future.delayed` dan memanggil API dari awal.
- **Penyebab Utama:** `AnnouncementRepository` belum menerapkan strategi *Stale-While-Revalidate* (SWR) dan `Dio` belum memiliki interceptor otomatis untuk *retry/caching*.
- **Dampak:** Layar menampilkan *circular progress indicator* kosong berulang kali, menguras paket data dan menurunkan responsivitas aplikasi.

### Masalah 4: Ketiadaan Paginasi (Pagination / Infinite Scroll) & Optimasi Memori Gambar
- **Gejala:** Jika daftar pengumuman bertambah banyak, seluruh data dimuat sekaligus ke memori.
- **Penyebab Utama:** Belum ada mekanisme paginasi *lazy loading* (`_scrollController` listener) serta belum ada pengaturan `memCacheWidth` / `memCacheHeight` untuk aset gambar.
- **Dampak:** Konsumsi memori heap meningkat pesat dan scroll terasa berat pada perangkat dengan RAM terbatas.

---

## 4. Rencana Solusi Optimasi

Berdasarkan temuan di atas, perbaikan yang akan diterapkan pada Praktikum Minggu 11 meliputi:
1. **Optimasi Rebuild Widget:** Menambahkan `const`, mengekstrak sub-widget mandiri, menerapkan `RepaintBoundary`, menggunakan Riverpod `select`, dan mengganti *anonymous function* dengan *tear-off callback*.
2. **Implementasi Paginasi & Lazy Loading:** Menerapkan `ListView.builder` dengan `ScrollController` listener untuk memuat data secara bertahap (batch per halaman).
3. **Optimasi Gambar & Memori:** Membatasi ukuran alokasi memori gambar dengan `memCacheWidth` dan `memCacheHeight` serta integrasi `CachedNetworkImage`.
4. **Optimasi Jaringan (Stale-While-Revalidate):** Menghadirkan memory cache pada repository agar data langsung tampil instan dari cache lokal, lalu diperbarui secara asinkron di latar belakang.
5. **Dio Interceptor:** Menambahkan interceptor untuk logging terpusat dan *auto-retry* saat terjadi gangguan koneksi.
