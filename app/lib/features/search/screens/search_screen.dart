import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/search_provider.dart';
import '../../home/widgets/feed_post_item.dart';

/// Layar Cari (/cari) dengan tab Postingan / Ruang / Orang, riwayat & topik.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  int _tabIndex = 0;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      ref.read(searchProvider.notifier).search(value);
    });
  }

  void _runImmediateSearch(String query, {bool saveHistory = true}) {
    _debounce?.cancel();
    _queryController.text = query;
    _queryController.selection = TextSelection.fromPosition(
      TextPosition(offset: query.length),
    );
    setState(() {});
    ref.read(searchProvider.notifier).search(query, saveHistory: saveHistory);
  }

  @override
  Widget build(BuildContext context) {
    final SearchState state = ref.watch(searchProvider);
    final bool hasQuery = _queryController.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: AppSpacing.headerPadding,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: AppTextField(
                      controller: _queryController,
                      hint: 'Cari cerita, ruang, atau @username',
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      prefixIcon: const Icon(
                        LucideIcons.search,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      suffixIcon: hasQuery
                          ? IconButton(
                              onPressed: () =>
                                  _runImmediateSearch('', saveHistory: false),
                              icon: const Icon(
                                LucideIcons.x,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            )
                          : null,
                      onChanged: _onQueryChanged,
                      onSubmitted: (String v) => _runImmediateSearch(v),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gapChip),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: Text('Batal', style: AppTextStyles.label),
                  ),
                ],
              ),
            ),
            AppTabs(
              tabs: const <String>['Postingan', 'Ruang', 'Orang'],
              selectedIndex: _tabIndex,
              onChanged: (int i) => setState(() => _tabIndex = i),
            ),
            Expanded(
              child: !hasQuery
                  ? _EmptyQuerySection(
                      recentSearches: state.recentSearches,
                      popularTopics: state.popularTopics,
                      onSelectTerm: (String term) => _runImmediateSearch(term),
                      onClearHistory: () =>
                          ref.read(searchProvider.notifier).clearHistory(),
                    )
                  : _SearchResultsSection(
                      state: state,
                      tabIndex: _tabIndex,
                      onRetry: () => _runImmediateSearch(
                        _queryController.text,
                        saveHistory: false,
                      ),
                      onLoadMore: () =>
                          ref.read(searchProvider.notifier).loadMorePosts(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyQuerySection extends StatelessWidget {
  const _EmptyQuerySection({
    required this.recentSearches,
    required this.popularTopics,
    required this.onSelectTerm,
    required this.onClearHistory,
  });

  final List<String> recentSearches;
  final List<String> popularTopics;
  final ValueChanged<String> onSelectTerm;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.screenPadding,
      children: <Widget>[
        if (recentSearches.isNotEmpty) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text('Pencarian terakhir', style: AppTextStyles.h3),
              ),
              TextButton(
                onPressed: onClearHistory,
                child: Text(
                  'Hapus semua',
                  style: AppTextStyles.meta.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gapChip),
          Wrap(
            spacing: AppSpacing.gapChip,
            runSpacing: AppSpacing.gapChip,
            children: recentSearches.map((String term) {
              return AppChip(label: term, onTap: () => onSelectTerm(term));
            }).toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        Text('Topik populer', style: AppTextStyles.h3),
        const SizedBox(height: AppSpacing.gapChip),
        if (popularTopics.isEmpty)
          Text('Belum ada topik populer minggu ini.', style: AppTextStyles.meta)
        else
          Wrap(
            spacing: AppSpacing.gapChip,
            runSpacing: AppSpacing.gapChip,
            children: popularTopics.map((String topic) {
              return AppChip(label: topic, onTap: () => onSelectTerm(topic));
            }).toList(growable: false),
          ),
      ],
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  const _SearchResultsSection({
    required this.state,
    required this.tabIndex,
    required this.onRetry,
    required this.onLoadMore,
  });

  final SearchState state;
  final int tabIndex;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (state.isLoading) {
      return ListView.builder(
        padding: AppSpacing.screenPadding,
        itemCount: 3,
        itemBuilder: (BuildContext context, int index) => Padding(
          padding: AppSpacing.itemBottom,
          child: tabIndex == 0
              ? const PostCardSkeleton()
              : const ListTileSkeleton(),
        ),
      );
    }

    if (state.error != null) {
      return ErrorState(message: state.error!, onRetry: onRetry);
    }

    if (tabIndex == 0) {
      if (state.posts.isEmpty) {
        return const EmptyState(
          icon: LucideIcons.search,
          title: 'Cerita tidak ditemukan',
          message: 'Coba kata kunci atau tagar yang berbeda ya.',
        );
      }
      return NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.extentAfter < 160) {
            onLoadMore();
          }
          return false;
        },
        child: ListView.builder(
          padding: AppSpacing.screenPadding,
          itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
          itemBuilder: (BuildContext context, int index) {
            if (index >= state.posts.length) {
              return const Padding(
                padding: AppSpacing.itemBottom,
                child: PostCardSkeleton(),
              );
            }
            return Padding(
              padding: AppSpacing.itemBottom,
              child: FeedPostItem(post: state.posts[index]),
            );
          },
        ),
      );
    }

    if (tabIndex == 1) {
      if (state.rooms.isEmpty) {
        return const EmptyState(
          icon: LucideIcons.users,
          title: 'Ruang tidak ditemukan',
          message: 'Coba cari nama kondisi atau topik Ruang lainnya.',
        );
      }
      return ListView.builder(
        padding: AppSpacing.screenPadding,
        itemCount: state.rooms.length,
        itemBuilder: (BuildContext context, int index) {
          final Room room = state.rooms[index];
          return Padding(
            padding: AppSpacing.itemBottom,
            child: AppListTile(
              title: room.name,
              subtitle: '${room.memberCount} anggota · ${room.category.label}',
              leading: AppAvatar(name: room.name),
              onTap: () => context.push('/ruang/${room.id}'),
            ),
          );
        },
      );
    }

    if (state.users.isEmpty) {
      return const EmptyState(
        icon: LucideIcons.user,
        title: 'Anggota tidak ditemukan',
        message: 'Coba periksa kembali ejaan username samaran.',
      );
    }
    return ListView.builder(
      padding: AppSpacing.screenPadding,
      itemCount: state.users.length,
      itemBuilder: (BuildContext context, int index) {
        final User user = state.users[index];
        return Padding(
          padding: AppSpacing.itemBottom,
          child: AppListTile(
            title: '@${user.username}',
            subtitle: user.bio.isNotEmpty ? user.bio : 'Anggota Immuno',
            leading: AppAvatar(name: user.username),
            onTap: () => context.push('/pengguna/${user.id}'),
          ),
        );
      },
    );
  }
}
