import '../models/announcement.dart';

class AnnouncementRepository {
  // Local cache memory (Stale-While-Revalidate)
  List<Announcement>? _localCache;
  DateTime? _lastCacheTime;

  bool get hasCache => _localCache != null && _localCache!.isNotEmpty;
  List<Announcement> get cachedAnnouncements => _localCache ?? [];
  DateTime? get lastCacheTime => _lastCacheTime;

  // Database simulasi internal
  List<Announcement> _generateMockData() {
    final now = DateTime.now();
    return [
      Announcement(
        id: '1',
        title: 'Jadwal UAS Semester Ganjil 2025/2026',
        body:
            'Ujian Akhir Semester akan dilaksanakan pada tanggal 15-20 Desember 2025. '
            'Silakan cek jadwal masing-masing mata kuliah di portal akademik. '
            'Pastikan tidak ada tunggakan administrasi sebelum ujian.',
        category: AnnouncementCategory.akademik,
        publishedAt: now.subtract(const Duration(hours: 2)),
        imageUrl: 'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=300',
      ),
      Announcement(
        id: '2',
        title: 'Seminar Nasional: AI untuk Indonesia',
        body:
            'Ikuti seminar nasional dengan tema "AI untuk Indonesia Emas 2045" '
            'yang akan diadakan di Auditorium Utama. Pembicara: Dr. Ir. Budi Santoso. '
            'Pendaftaran gratis untuk 100 peserta pertama.',
        category: AnnouncementCategory.event,
        publishedAt: now.subtract(const Duration(hours: 5)),
        imageUrl: 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=300',
      ),
      Announcement(
        id: '3',
        title: 'Jadwal kuliah berubah',
        body:
            'Kelas Mobile pindah ke Ruang A2 jam 13.00 mulai pekan depan. '
            'Mohon diperhatikan perubahan jadwal ini.',
        category: AnnouncementCategory.akademik,
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
      Announcement(
        id: '4',
        title: 'Pembayaran UKT Semester Genap',
        body:
            'Batas akhir pembayaran UKT Semester Genap adalah 30 November 2025. '
            'Pembayaran dapat dilakukan melalui bank partner atau virtual account. '
            'Keterlambatan akan dikenakan denda.',
        category: AnnouncementCategory.umum,
        publishedAt: now.subtract(const Duration(days: 2)),
      ),
      Announcement(
        id: '5',
        title: 'Workshop Flutter untuk Pemula',
        body:
            'Workshop Flutter akan diadakan pada tanggal 25 November 2025 di Lab Komputer. '
            'Materi: dasar Flutter, widget, state management, dan deploy ke Play Store. '
            'Kuota terbatas!',
        category: AnnouncementCategory.event,
        publishedAt: now.subtract(const Duration(days: 3)),
        imageUrl: 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=300',
      ),
      Announcement(
        id: '6',
        title: 'Libur Nasional Hari Guru',
        body:
            'Kegiatan perkuliahan diliburkan pada tanggal 25 November 2025 '
            'dalam rangka Hari Guru Nasional. Perkuliahan akan dilanjutkan '
            'pada tanggal 26 November 2025.',
        category: AnnouncementCategory.umum,
        publishedAt: now.subtract(const Duration(days: 4)),
      ),
      Announcement(
        id: '7',
        title: 'Pendaftaran Beasiswa Unggulan Kampus',
        body:
            'Program beasiswa unggulan semester depan telah dibuka bagi mahasiswa aktif dengan IPK minimal 3.50. Segera submit berkas melalui portal beasiswa.',
        category: AnnouncementCategory.akademik,
        publishedAt: now.subtract(const Duration(days: 5)),
      ),
      Announcement(
        id: '8',
        title: 'Kompetisi Hackathon Mobile App 2026',
        body:
            'Ajang bergengsi pembuatan aplikasi mobile kreatif dengan hadiah puluhan juta rupiah. Pendaftaran tim maksimal 3 orang.',
        category: AnnouncementCategory.event,
        publishedAt: now.subtract(const Duration(days: 6)),
        imageUrl: 'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?w=300',
      ),
    ];
  }

  /// Implementasi Stale-While-Revalidate (SWR) sesuai Jobsheet Slide 6
  Future<List<Announcement>> fetchWithSWR({
    void Function(List<Announcement> freshData)? onFreshData,
  }) async {
    // 1. Tampilkan cache segera (jika ada data di memori)
    final cached = _localCache;
    if (cached != null && cached.isNotEmpty) {
      // 2. Fetch fresh data di background secara asinkron
      _revalidateBackground(onFreshData);
      return cached;
    }

    // Jika belum ada cache, tunggu network dan simpan cache baru
    return _fetchAndCache(onFreshData);
  }

  Future<void> _revalidateBackground(
    void Function(List<Announcement> freshData)? onFreshData,
  ) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final fresh = _generateMockData();
      _localCache = List.from(fresh);
      _lastCacheTime = DateTime.now();
      if (onFreshData != null) {
        onFreshData(fresh);
      }
    } catch (_) {
      // Background revalidation error tidak mengganggu UI cache yang sedang tampil
    }
  }

  Future<List<Announcement>> _fetchAndCache(
    void Function(List<Announcement> freshData)? onFreshData,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final fresh = _generateMockData();
    _localCache = List.from(fresh);
    _lastCacheTime = DateTime.now();
    if (onFreshData != null) {
      onFreshData(fresh);
    }
    return fresh;
  }

  Future<List<Announcement>> fetchAll() async {
    return fetchWithSWR();
  }

  /// Paginasi (Infinite Scroll) batch per halaman
  Future<List<Announcement>> fetchPage({required int page, int pageSize = 4}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final all = _generateMockData();
    final startIndex = (page - 1) * pageSize;
    if (startIndex >= all.length) {
      return [];
    }
    final endIndex = (startIndex + pageSize < all.length)
        ? startIndex + pageSize
        : all.length;
    final pageItems = all.sublist(startIndex, endIndex);

    // Update partial cache
    if (_localCache == null) {
      _localCache = List.from(pageItems);
    } else {
      for (final item in pageItems) {
        if (!_localCache!.any((e) => e.id == item.id)) {
          _localCache!.add(item);
        }
      }
    }
    return pageItems;
  }

  Future<Announcement?> findById(String id) async {
    // Cache-First untuk data individual
    if (_localCache != null) {
      try {
        return _localCache!.firstWhere((a) => a.id == id);
      } catch (_) {}
    }

    final all = await fetchAll();
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  void clearCache() {
    _localCache = null;
    _lastCacheTime = null;
  }
}
