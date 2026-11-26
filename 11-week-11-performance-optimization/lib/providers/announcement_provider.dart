import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/announcement_repository.dart';
import '../models/announcement.dart';

// Provider repository
final announcementRepositoryProvider = Provider<AnnouncementRepository>(
  (ref) => AnnouncementRepository(),
);

// Filter kategori
final selectedCategoryProvider = StateProvider<AnnouncementCategory?>(
  (ref) => null,
);

// List pengumuman (async dengan dukungan paginasi)
final announcementListProvider =
    AsyncNotifierProvider<AnnouncementListNotifier, List<Announcement>>(
      AnnouncementListNotifier.new,
    );

class AnnouncementListNotifier extends AsyncNotifier<List<Announcement>> {
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  @override
  Future<List<Announcement>> build() async {
    _page = 1;
    _hasMore = true;
    _isLoadingMore = false;
    return ref.watch(announcementRepositoryProvider).fetchPage(page: _page, pageSize: 4);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    _page = 1;
    _hasMore = true;
    _isLoadingMore = false;
    state = await AsyncValue.guard(
      () => ref.read(announcementRepositoryProvider).fetchPage(page: _page, pageSize: 4),
    );
  }

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;

    try {
      final nextPage = _page + 1;
      final newItems = await ref
          .read(announcementRepositoryProvider)
          .fetchPage(page: nextPage, pageSize: 4);

      if (newItems.isEmpty) {
        _hasMore = false;
      } else {
        _page = nextPage;
        final current = state.value ?? [];
        state = AsyncData([...current, ...newItems]);
      }
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> markAsRead(String id) async {
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current.map((a) => a.id == id ? a.copyWith(isRead: true) : a).toList(),
    );
  }
}

// Filter berdasarkan kategori terpilih
final filteredAnnouncementsProvider = Provider<List<Announcement>>((ref) {
  final all = ref.watch(announcementListProvider).value ?? [];
  final selected = ref.watch(selectedCategoryProvider);

  if (selected == null) return all;
  return all.where((a) => a.category == selected).toList();
});

// Cari pengumuman berdasarkan ID
final announcementByIdProvider = FutureProvider.family<Announcement?, String>((
  ref,
  id,
) async {
  final repo = ref.watch(announcementRepositoryProvider);
  return repo.findById(id);
});
