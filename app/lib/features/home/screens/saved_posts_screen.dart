import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/models/models.dart';
import '../../../providers/posts_provider.dart';
import '../widgets/feed_post_item.dart';

/// Layar Postingan Tersimpan (/tersimpan) dengan tab Postingan dan Media.
class SavedPostsScreen extends ConsumerStatefulWidget {
  const SavedPostsScreen({super.key});

  @override
  ConsumerState<SavedPostsScreen> createState() => _SavedPostsScreenState();
}

class _SavedPostsScreenState extends ConsumerState<SavedPostsScreen> {
  int _tabIndex = 0;

  Future<void> _removeSaved(Post post) async {
    await ref.read(savedPostsProvider.notifier).removeSaved(post.id);
    if (!mounted) return;
    showAppSnackBar(context, 'Dihapus dari tersimpan');
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Post>> savedAsync = ref.watch(savedPostsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const AppSubHeader(title: 'Tersimpan', compactTitle: true),
            AppTabs(
              tabs: const <String>['Postingan', 'Media'],
              selectedIndex: _tabIndex,
              onChanged: (int i) => setState(() => _tabIndex = i),
            ),
            Expanded(
              child: savedAsync.when(
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPadding,
                  itemCount: 3,
                  itemBuilder: (BuildContext context, int index) =>
                      const Padding(
                    padding: AppSpacing.itemBottom,
                    child: PostCardSkeleton(),
                  ),
                ),
                error: (Object error, StackTrace stackTrace) => ErrorState(
                  message: error.toString(),
                  onRetry: () =>
                      ref.read(savedPostsProvider.notifier).refresh(),
                ),
                data: (List<Post> posts) {
                  if (posts.isEmpty) {
                    return const EmptyState(
                      icon: LucideIcons.bookmark,
                      title: 'Belum ada yang tersimpan',
                      message:
                          'Ketuk ikon simpan pada cerita yang ingin kamu baca lagi nanti.',
                    );
                  }

                  if (_tabIndex == 1) {
                    final List<Post> mediaPosts = posts
                        .where((Post p) => p.media.isNotEmpty)
                        .toList(growable: false);
                    if (mediaPosts.isEmpty) {
                      return const EmptyState(
                        icon: LucideIcons.image,
                        title: 'Belum ada media tersimpan',
                        message:
                            'Cerita dengan foto atau video yang kamu simpan akan tampil di sini.',
                      );
                    }
                    return ListView(
                      padding: AppSpacing.screenPadding,
                      children: <Widget>[
                        MediaGrid(
                          labels: mediaPosts
                              .map((Post p) => p.media.first.label)
                              .toList(growable: false),
                          onItemTap: (int idx) =>
                              context.push('/post/${mediaPosts[idx].id}'),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: AppSpacing.screenPadding,
                    itemCount: posts.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Post post = posts[index];
                      return Padding(
                        padding: AppSpacing.itemBottom,
                        child: FeedPostItem(
                          post: post,
                          trailing: TextButton(
                            onPressed: () => _removeSaved(post),
                            child: Text(
                              'Hapus tersimpan',
                              style: AppTextStyles.tagBold.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
