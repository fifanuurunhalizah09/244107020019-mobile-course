import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../messaging/push_service.dart';
import '../models/announcement.dart';
import '../providers/announcement_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/announcement_card.dart';
import '../widgets/empty_state.dart';
import '../routes.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String? _fcmTokenPreview;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _setupFcm());
  }

  void _onScroll() {
    // Paginasi: Muat halaman berikutnya saat posisi scroll mendekati 200px sebelum akhir
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      ref.read(announcementListProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _setupFcm() async {
    try {
      final dio = Dio(BaseOptions(baseUrl: 'https://example-campus-api.test'));

      await initFcmToken(
        onToken: (token) async {
          if (!mounted) return;
          setState(() {
            _fcmTokenPreview = shortToken(token);
          });
          try {
            await dio.post(
              '/devices',
              data: {'fcm_token': token, 'platform': 'android'},
            );
          } catch (_) {
            // Endpoint mock, abaikan
          }
        },
      );

      listenForeground((route) {
        if (!mounted) return;
        context.go(route);
      });

      await handleTerminated((route) {
        if (!mounted) return;
        context.go(route);
      });
    } catch (_) {
      // Abaikan pada environment pengujian / tanpa konfigurasi Firebase
    }
  }

  void _handleAnnouncementTap(String id) {
    ref.read(announcementListProvider.notifier).markAsRead(id);
    context.go('/pengumuman/$id');
  }

  Future<void> _handleRefresh() {
    return ref.read(announcementListProvider.notifier).refresh();
  }

  void _handleLogout() {
    ref.read(authStateProvider.notifier).logout();
  }

  void _handleNavigateAiChat() {
    context.go(AppRoutes.aiChat);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, Mahasiswa 👋',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Text(
              'Campus Notify',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Kartu FCM Token (Ekstraksi widget terpisah)
            if (_fcmTokenPreview != null)
              SliverToBoxAdapter(
                child: FcmBannerCard(tokenPreview: _fcmTokenPreview!),
              ),

            // Filter kategori terisolasi (Hanya rebuild bar saat kategori berganti)
            const SliverToBoxAdapter(
              child: CategoryFilterBar(),
            ),

            // List pengumuman terisolasi (Hanya rebuild list saat data/filter berubah)
            AnnouncementListSliver(onAnnouncementTap: _handleAnnouncementTap),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _handleNavigateAiChat,
        icon: const Icon(Icons.smart_toy),
        label: const Text('Tanya AI'),
      ),
    );
  }
}

/// Widget banner FCM terisolasi dengan const constructor
class FcmBannerCard extends StatelessWidget {
  const FcmBannerCard({super.key, required this.tokenPreview});

  final String tokenPreview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.notifications_active, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifikasi Aktif',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    'FCM: $tokenPreview',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bar filter kategori yang hanya me-rebuild dirinya sendiri saat kategori berubah
class CategoryFilterBar extends ConsumerWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Membaca state kategori terpilih secara selektif
    final selected = ref.watch(selectedCategoryProvider);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _CategoryChoiceChip(
              label: 'Semua',
              isSelected: selected == null,
              onSelected: () =>
                  ref.read(selectedCategoryProvider.notifier).state = null,
              scheme: scheme,
            ),
            const SizedBox(width: 8),
            ...AnnouncementCategory.values.map(
              (category) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _CategoryChoiceChip(
                  label: category.label,
                  isSelected: selected == category,
                  onSelected: () => ref
                      .read(selectedCategoryProvider.notifier)
                      .state = category,
                  scheme: scheme,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChoiceChip extends StatelessWidget {
  const _CategoryChoiceChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
    required this.scheme,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      labelStyle: TextStyle(
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? scheme.onPrimary : scheme.onSurface,
      ),
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
    );
  }
}

/// Sliver pengumuman yang menggunakan Riverpod select & builder untuk efisiensi
class AnnouncementListSliver extends ConsumerWidget {
  const AnnouncementListSliver({
    super.key,
    required this.onAnnouncementTap,
  });

  final void Function(String id) onAnnouncementTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(announcementListProvider);
    final filtered = ref.watch(filteredAnnouncementsProvider);
    final selected = ref.watch(selectedCategoryProvider);

    return announcementsAsync.when(
      loading: () => const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => SliverFillRemaining(
        child: EmptyState(
          icon: Icons.error_outline,
          title: 'Gagal memuat',
          subtitle: '$e',
          actionLabel: 'Coba lagi',
          onAction: () => ref.read(announcementListProvider.notifier).refresh(),
        ),
      ),
      data: (_) {
        if (filtered.isEmpty) {
          return SliverFillRemaining(
            child: EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Tidak ada pengumuman',
              subtitle: selected == null
                  ? 'Belum ada pengumuman untuk saat ini.'
                  : 'Tidak ada pengumuman kategori ${selected.label}.',
            ),
          );
        }

        final notifier = ref.read(announcementListProvider.notifier);
        final showLoadingMore = notifier.isLoadingMore && notifier.hasMore;
        final itemCount = filtered.length + (showLoadingMore ? 1 : 0);

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList.builder(
            itemCount: itemCount,
            itemBuilder: (_, i) {
              if (i == filtered.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final announcement = filtered[i];
              return AnnouncementCard(
                key: ValueKey(announcement.id),
                announcement: announcement,
                onTap: () => onAnnouncementTap(announcement.id),
              );
            },
          ),
        );
      },
    );
  }
}
