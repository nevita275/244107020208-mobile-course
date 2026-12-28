import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_testing_qa/core/failures.dart';
import 'package:week12_testing_qa/features/posts/domain/entities/post.dart';
import 'package:week12_testing_qa/features/posts/domain/repositories/post_repository.dart';
import 'package:week12_testing_qa/features/posts/presentation/pages/posts_page.dart';
import 'package:week12_testing_qa/features/posts/presentation/providers/posts_providers.dart';
import 'package:week12_testing_qa/providers/app_providers.dart';

class _FakePostRepository implements PostRepository {
  @override
  Future<({List<Post> posts, DateTime? cachedAt, Failure? failure})>
  readCached() async {
    return (
      posts: const <Post>[],
      cachedAt: DateTime(2026, 10, 1),
      failure: null,
    );
  }

  @override
  Future<({List<Post> posts, Failure? failure})> fetchRemote() async {
    return (posts: const <Post>[], failure: null);
  }

  @override
  Future<Failure?> saveCache(List<Post> posts) async => null;
}

void main() {
  Future<ProviderContainer> pumpPostsPage(
    WidgetTester tester,
    PostRepository repository, {
    bool offline = false,
  }) async {
    final container = ProviderContainer(
      overrides: [postRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    if (offline) {
      container.read(forceOfflineProvider.notifier).toggle();
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PostsPage()),
      ),
    );
    await tester.pump();
    return container;
  }

  testWidgets('loading dan data posts ditampilkan', (tester) async {
    final remote = Completer<List<Post>>();
    final repository = _LoadingPostRepository(remote: remote);
    await pumpPostsPage(tester, repository);

    expect(find.byType(CircularProgressIndicator), findsWidgets);

    remote.complete([Post(userId: 1, id: 1, title: 'Post palsu', body: 'Isi')]);
    await tester.pumpAndSettle();

    expect(find.text('Post palsu'), findsOneWidget);
  });

  testWidgets('data posts kosong menampilkan empty state', (tester) async {
    await pumpPostsPage(tester, _FakePostRepository());

    await tester.pumpAndSettle();

    expect(find.text('Belum ada posts'), findsOneWidget);
  });

  testWidgets('offline tanpa cache menampilkan error', (tester) async {
    await pumpPostsPage(tester, _FakePostRepository(), offline: true);

    await tester.pumpAndSettle();

    expect(find.textContaining('Offline'), findsWidgets);
  });
}

class _LoadingPostRepository implements PostRepository {
  _LoadingPostRepository({required this.remote});

  final Completer<List<Post>> remote;

  @override
  Future<({List<Post> posts, DateTime? cachedAt, Failure? failure})>
  readCached() async => (posts: const <Post>[], cachedAt: null, failure: null);

  @override
  Future<({List<Post> posts, Failure? failure})> fetchRemote() async {
    return (posts: await remote.future, failure: null);
  }

  @override
  Future<Failure?> saveCache(List<Post> posts) async => null;
}
