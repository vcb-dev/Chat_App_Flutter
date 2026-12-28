import 'dart:async';

import 'package:chat_app/app/router/routes.dart';
import 'package:chat_app/core/widgets/error_view.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:chat_app/features/diary/domain/diary_feed_source.dart';
import 'package:chat_app/features/diary/domain/entities/diary_post.dart';
import 'package:chat_app/features/diary/presentation/providers/diary_feed_provider.dart';
import 'package:chat_app/features/diary/presentation/providers/diary_news_sync.dart';
import 'package:chat_app/features/diary/presentation/providers/diary_unread_provider.dart';
import 'package:chat_app/features/diary/presentation/widgets/diary_compose_sheet.dart';
import 'package:chat_app/features/diary/presentation/widgets/diary_post_card.dart';
import 'package:chat_app/features/diary/presentation/widgets/diary_post_menu.dart';
import 'package:chat_app/features/diary/presentation/widgets/diary_tokens.dart';
import 'package:chat_app/features/diary/presentation/widgets/diary_top_bar.dart';
import 'package:chat_app/features/news/data/providers/news_repository_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage>
    with SingleTickerProviderStateMixin {
  final _search = TextEditingController();
  var _markedNewsSeen = false;
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: DiaryFeedSource.values.length, vsync: this);
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  List<DiaryPost> _visible(List<DiaryPost> posts) {
    final query = _search.text.trim().toLowerCase();
    if (query.isEmpty) return posts;
    return posts
        .where(
          (post) =>
              post.author.name.toLowerCase().contains(query) ||
              post.caption.toLowerCase().contains(query),
        )
        .toList();
  }

  void _markNewsSeenOnce() {
    if (_markedNewsSeen) return;
    _markedNewsSeen = true;
    Future.microtask(() => ref.read(newsRepositoryProvider).markNewsSeen());
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(diaryNewsSyncProvider);
    _markNewsSeenOnce();
    final user = ref.watch(authControllerProvider).user;
    final name = user?.displayName ?? 'Bạn';
    final avatar = user?.avatarUrl;
    final unread = ref.watch(diaryUnreadProvider).valueOrNull ?? 0;
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: DiaryTokens.feedBg,
      body: Column(
        children: [
          DiaryTopBar(
            searchController: _search,
            unreadCount: unread,
            onGalleryTap: () => context.push(AppRoutes.gallery),
            onNotificationTap: () =>
                context.push(AppRoutes.diaryNotifications),
          ),
          Material(
            color: Colors.white,
            child: TabBar(
              controller: _tabs,
              labelColor: primary,
              unselectedLabelColor: Colors.black54,
              indicatorColor: primary,
              tabs: [
                for (final source in DiaryFeedSource.values)
                  Tab(text: source.tabLabel),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                for (final source in DiaryFeedSource.values)
                  _DiarySourceFeed(
                    source: source,
                    searchVisible: _visible,
                    userName: name,
                    userAvatar: avatar,
                    userId: user?.id,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiarySourceFeed extends ConsumerWidget {
  const _DiarySourceFeed({
    required this.source,
    required this.searchVisible,
    required this.userName,
    required this.userAvatar,
    required this.userId,
  });

  final DiaryFeedSource source;
  final List<DiaryPost> Function(List<DiaryPost>) searchVisible;
  final String userName;
  final String? userAvatar;
  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(diaryFeedProvider(source));
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return feed.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: e.toString(),
        onRetry: () => ref.read(diaryFeedProvider(source).notifier).refresh(),
      ),
      data: (state) {
        final posts = searchVisible(state.posts);
        final emptyLabel = source == DiaryFeedSource.github
            ? 'Chưa có bài từ GitHub'
            : 'Chưa có bài từ Facebook';

        return RefreshIndicator(
          onRefresh: () =>
              ref.read(diaryFeedProvider(source).notifier).refresh(),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification &&
                  notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 240) {
                ref.read(diaryFeedProvider(source).notifier).loadMore();
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (posts.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(emptyLabel)),
                  )
                else
                  SliverList.separated(
                    itemCount: posts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final post = posts[index];
                      return DiaryPostCard(
                        post: post,
                        myUserId: userId ?? '',
                        currentUserName: userName,
                        currentUserAvatarUrl: userAvatar,
                        onOpenDetail: () =>
                            context.push(AppRoutes.diaryPostPath(post.id)),
                        onLike: () => ref
                            .read(diaryFeedProvider(source).notifier)
                            .toggleLike(post.id),
                        onMore: isOwnDiaryPost(post, userId)
                            ? () {
                                showDiaryPostMenu(
                                  context,
                                  onEdit: () => unawaited(
                                    openDiaryCompose(
                                      context,
                                      ref,
                                      editPostId: post.id,
                                    ),
                                  ),
                                );
                              }
                            : null,
                      );
                    },
                  ),
                if (state.loadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  )
                else if (posts.isNotEmpty && state.nextCursor == null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        'Bạn đã xem hết các bài viết mới',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}