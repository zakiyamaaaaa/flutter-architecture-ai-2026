import 'package:flutter_architecture_ai/features/cart/data/repositories/cart_repository.dart';
import 'package:flutter_architecture_ai/features/favorites/data/data_sources/favorites_data_source.dart';
import 'package:flutter_architecture_ai/features/favorites/data/repositories/favorites_repository.dart';
import 'package:flutter_architecture_ai/features/favorites/presentation/view_models/favorites_view_model.dart';
import 'package:flutter_architecture_ai/features/products/presentation/view_models/product_detail_view_model.dart';
import 'package:flutter_architecture_ai/features/products/presentation/view_models/product_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

void main() {
  late FakeProductRepository productRepository;
  late InMemoryCartRepository cartRepository;
  late FavoritesRepositoryImpl favoritesRepository;

  setUp(() {
    productRepository = FakeProductRepository([
      buildProduct(id: 'a'),
      buildProduct(id: 'b'),
      buildProduct(id: 'c'),
    ]);
    cartRepository = InMemoryCartRepository();
    favoritesRepository = FavoritesRepositoryImpl(
      InMemoryFavoritesDataSource(),
    );
  });

  FavoritesViewModel buildFavorites() => FavoritesViewModel(
    productRepository: productRepository,
    favoritesRepository: favoritesRepository,
  );

  ProductListViewModel buildList() => ProductListViewModel(
    productRepository: productRepository,
    cartRepository: cartRepository,
    favoritesRepository: favoritesRepository,
  );

  ProductDetailViewModel buildDetail(String id) => ProductDetailViewModel(
    productId: id,
    productRepository: productRepository,
    cartRepository: cartRepository,
    favoritesRepository: favoritesRepository,
  );

  group('FavoritesViewModel', () {
    test('お気に入り登録順の商品のみを返す', () async {
      favoritesRepository
        ..toggle('c')
        ..toggle('a');
      final vm = buildFavorites();
      await vm.load();
      expect(vm.favoriteProducts.map((p) => p.id), ['c', 'a']);
    });

    test('商品情報が存在しないIDは除外する', () async {
      favoritesRepository
        ..toggle('a')
        ..toggle('deleted');
      final vm = buildFavorites();
      await vm.load();
      expect(vm.favoriteProducts.map((p) => p.id), ['a']);
    });

    test('商品が未取得なら load で取得して表示する', () async {
      productRepository.loaded = false;
      favoritesRepository.toggle('b');
      final vm = buildFavorites();
      expect(vm.favoriteProducts, isEmpty);
      final future = vm.load();
      expect(vm.isLoading, isTrue);
      await future;
      expect(vm.favoriteProducts.map((p) => p.id), ['b']);
    });

    test('取得失敗時はエラーメッセージを持つ', () async {
      productRepository
        ..loaded = false
        ..shouldFail = true;
      final vm = buildFavorites();
      await vm.load();
      expect(vm.errorMessage, isNotNull);
    });

    test('dispose後はお気に入り変更を購読しない', () {
      final vm = buildFavorites();
      var notified = 0;
      vm.addListener(() => notified++);
      vm.dispose();
      favoritesRepository.toggle('a');
      expect(notified, 0);
    });
  });

  group('画面間のお気に入り同期', () {
    test('一覧で登録すると詳細・お気に入り一覧に即座に反映される', () async {
      final list = buildList();
      final detail = buildDetail('a');
      final favorites = buildFavorites();
      await favorites.load();
      var detailNotified = 0;
      var favoritesNotified = 0;
      detail.addListener(() => detailNotified++);
      favorites.addListener(() => favoritesNotified++);

      list.toggleFavorite('a');

      expect(list.isFavorite('a'), isTrue);
      expect(list.favoriteCount, 1);
      expect(detail.isFavorite, isTrue);
      expect(favorites.favoriteProducts.map((p) => p.id), ['a']);
      expect(detailNotified, 1);
      expect(favoritesNotified, 1);
    });

    test('詳細で登録すると一覧に即座に反映される', () {
      final list = buildList();
      final detail = buildDetail('b');
      var listNotified = 0;
      list.addListener(() => listNotified++);

      detail.toggleFavorite();

      expect(list.isFavorite('b'), isTrue);
      expect(listNotified, 1);
    });

    test('お気に入り一覧で解除すると一覧・詳細に即座に反映される', () async {
      favoritesRepository.toggle('c');
      final list = buildList();
      final detail = buildDetail('c');
      final favorites = buildFavorites();
      await favorites.load();

      favorites.toggleFavorite('c');

      expect(favorites.favoriteProducts, isEmpty);
      expect(list.isFavorite('c'), isFalse);
      expect(list.favoriteCount, 0);
      expect(detail.isFavorite, isFalse);
    });
  });
}
