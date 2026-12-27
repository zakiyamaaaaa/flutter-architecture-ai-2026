import 'package:flutter_architecture_ai/features/favorites/data/data_sources/favorites_data_source.dart';
import 'package:flutter_architecture_ai/features/favorites/data/repositories/favorites_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingFavoritesDataSource implements FavoritesDataSource {
  @override
  Future<List<String>> load() async => throw Exception('read error');

  @override
  Future<void> save(List<String> productIds) async =>
      throw Exception('write error');
}

void main() {
  group('FavoritesRepositoryImpl', () {
    test('toggle で登録・解除でき、変更ごとに通知する', () {
      final repo = FavoritesRepositoryImpl(InMemoryFavoritesDataSource());
      var notified = 0;
      repo.addListener(() => notified++);

      repo.toggle('a');
      expect(repo.isFavorite('a'), isTrue);
      repo.toggle('a');
      expect(repo.isFavorite('a'), isFalse);
      expect(notified, 2);
    });

    test('状態が変わらない setFavorite は通知しない', () {
      final repo = FavoritesRepositoryImpl(InMemoryFavoritesDataSource());
      var notified = 0;
      repo.addListener(() => notified++);

      repo.setFavorite('a', favorite: false);
      repo.setFavorite('b', favorite: true);
      repo.setFavorite('b', favorite: true);
      expect(notified, 1);
    });

    test('productIds は登録順を保持する', () {
      final repo =
          FavoritesRepositoryImpl(InMemoryFavoritesDataSource())
            ..toggle('c')
            ..toggle('a')
            ..toggle('b');
      expect(repo.productIds, ['c', 'a', 'b']);
    });

    test('変更内容が永続化され、別インスタンスで復元できる（再起動相当）', () async {
      final dataSource = InMemoryFavoritesDataSource();
      final first =
          FavoritesRepositoryImpl(dataSource)
            ..toggle('a')
            ..toggle('b')
            ..toggle('a');
      await first.flush();

      final restarted = FavoritesRepositoryImpl(dataSource);
      var notified = 0;
      restarted.addListener(() => notified++);
      await restarted.load();

      expect(restarted.productIds, ['b']);
      expect(notified, 1);
    });

    test('読み込み・保存に失敗してもメモリ上の状態で動作を継続する', () async {
      final repo = FavoritesRepositoryImpl(_FailingFavoritesDataSource());
      await repo.load();
      expect(repo.productIds, isEmpty);

      repo.toggle('a');
      await repo.flush();
      expect(repo.isFavorite('a'), isTrue);
    });
  });
}
