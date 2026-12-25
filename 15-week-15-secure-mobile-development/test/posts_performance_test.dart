import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_clean_notes/core/failures.dart';
import 'package:week7_clean_notes/features/posts/domain/entities/post.dart';
import 'package:week7_clean_notes/features/posts/domain/repositories/post_repository.dart';
import 'package:week7_clean_notes/features/posts/presentation/providers/posts_providers.dart';

class BlockingPostRepository implements PostRepository {
  final fetchStarted = Completer<void>();
  final release = Completer<void>();
  int fetchCalls = 0;

  @override
  Future<CachedPostsResult> readCached() async {
    return (posts: const <Post>[], cachedAt: null, failure: null);
  }

  @override
  Future<PostsResult> fetchPosts() async {
    fetchCalls++;
    if (!fetchStarted.isCompleted) fetchStarted.complete();
    await release.future;
    return (
      posts: const [Post(id: 1, userId: 1, title: 'Post', body: 'Body')],
      failure: null,
    );
  }

  @override
  Future<({Failure? failure})> writeCached(List<Post> posts) async {
    return (failure: null);
  }
}

/// Berhasil pada permintaan pertama, lalu gagal seperti saat offline.
class GoesOfflinePostRepository implements PostRepository {
  bool online = true;

  @override
  Future<CachedPostsResult> readCached() async {
    return (posts: const <Post>[], cachedAt: null, failure: null);
  }

  @override
  Future<PostsResult> fetchPosts() async {
    if (!online) {
      return (posts: const <Post>[], failure: const NetworkFailure('Offline.'));
    }
    return (
      posts: const [Post(id: 1, userId: 1, title: 'Post', body: 'Body')],
      failure: null,
    );
  }

  @override
  Future<({Failure? failure})> writeCached(List<Post> posts) async {
    return (failure: null);
  }
}

void main() {
  test('refresh gagal menandai post sebagai cache, lalu pulih', () async {
    final repository = GoesOfflinePostRepository();
    final container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    expect((await container.read(postsProvider.future)).fromCache, isFalse);

    repository.online = false;
    await container.read(postsProvider.notifier).refresh();
    final offline = container.read(postsProvider).value!;
    expect(offline.posts, hasLength(1));
    expect(offline.failure, isNotNull);
    expect(offline.fromCache, isTrue);

    repository.online = true;
    await container.read(postsProvider.notifier).refresh();
    final recovered = container.read(postsProvider).value!;
    expect(recovered.fromCache, isFalse);
    expect(recovered.failure, isNull);
  });

  test(
    'PostsNotifier tidak mengirim request ganda yang sedang berjalan',
    () async {
      final repository = BlockingPostRepository();
      final container = ProviderContainer(
        overrides: [postRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final initialLoad = container.read(postsProvider.future);
      await repository.fetchStarted.future;
      final refresh = container.read(postsProvider.notifier).refresh();

      repository.release.complete();
      await Future.wait([initialLoad, refresh]);

      expect(repository.fetchCalls, 1);
    },
  );
}
