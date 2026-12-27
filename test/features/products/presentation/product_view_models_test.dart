import 'package:flutter_architecture_ai/features/cart/data/repositories/cart_repository.dart';
import 'package:flutter_architecture_ai/features/favorites/data/data_sources/favorites_data_source.dart';
import 'package:flutter_architecture_ai/features/favorites/data/repositories/favorites_repository.dart';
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
      buildProduct(id: 'a', stock: 2),
      buildProduct(id: 'b', stock: 0),
    ]);
    cartRepository = InMemoryCartRepository();
    favoritesRepository = FavoritesRepositoryImpl(
      InMemoryFavoritesDataSource(),
    );
  });

  group('ProductListViewModel', () {
    test('loadで loading → 商品一覧 に遷移する', () async {
      final vm = ProductListViewModel(
        productRepository: productRepository,
        cartRepository: cartRepository,
        favoritesRepository: favoritesRepository,
      );
      final future = vm.load();
      expect(vm.isLoading, isTrue);
      await future;
      expect(vm.isLoading, isFalse);
      expect(vm.products, hasLength(2));
      expect(vm.errorMessage, isNull);
    });

    test('取得失敗時はエラーメッセージを持つ', () async {
      productRepository.shouldFail = true;
      final vm = ProductListViewModel(
        productRepository: productRepository,
        cartRepository: cartRepository,
        favoritesRepository: favoritesRepository,
      );
      await vm.load();
      expect(vm.errorMessage, isNotNull);
      expect(vm.products, isEmpty);
    });

    test('カート変更を購読しバッジ数を更新する', () {
      final vm = ProductListViewModel(
        productRepository: productRepository,
        cartRepository: cartRepository,
        favoritesRepository: favoritesRepository,
      );
      var notified = 0;
      vm.addListener(() => notified++);
      cartRepository.add('a', amount: 2);
      expect(vm.cartItemCount, 2);
      expect(notified, 1);
    });

    test('dispose後はカート変更を購読しない', () {
      final vm = ProductListViewModel(
        productRepository: productRepository,
        cartRepository: cartRepository,
        favoritesRepository: favoritesRepository,
      );
      var notified = 0;
      vm.addListener(() => notified++);
      vm.dispose();
      expect(() => cartRepository.add('a'), returnsNormally);
      expect(notified, 0);
    });
  });

  group('ProductDetailViewModel', () {
    ProductDetailViewModel build(String id) => ProductDetailViewModel(
      productId: id,
      productRepository: productRepository,
      cartRepository: cartRepository,
      favoritesRepository: favoritesRepository,
    );

    test('キャッシュ済みなら即座に商品を持つ', () {
      expect(build('a').product?.id, 'a');
    });

    test('未取得なら load で取得する', () async {
      productRepository.loaded = false;
      final vm = build('a');
      expect(vm.product, isNull);
      await vm.load();
      expect(vm.product?.id, 'a');
    });

    test('存在しないIDはエラー', () async {
      final vm = build('zzz');
      await vm.load();
      expect(vm.product, isNull);
      expect(vm.errorMessage, isNotNull);
    });

    test('在庫の範囲でカートに追加でき、上限で limitReached になる', () {
      final vm = build('a');
      expect(vm.addToCartAvailability, AddToCartAvailability.available);
      expect(vm.addToCart(), isTrue);
      expect(vm.addToCart(), isTrue);
      expect(vm.quantityInCart, 2);
      expect(vm.addToCartAvailability, AddToCartAvailability.limitReached);
      expect(vm.addToCart(), isFalse);
      expect(cartRepository.quantityOf('a'), 2);
    });

    test('在庫切れは追加できない', () {
      final vm = build('b');
      expect(vm.addToCartAvailability, AddToCartAvailability.outOfStock);
      expect(vm.addToCart(), isFalse);
      expect(cartRepository.quantities, isEmpty);
    });
  });
}
