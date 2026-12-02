import 'package:flutter_architecture_ai/core/models/product_category.dart';
import 'package:flutter_architecture_ai/features/products/data/data_sources/product_data_source.dart';
import 'package:flutter_architecture_ai/features/products/data/repositories/product_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

void main() {
  final json = <Map<String, Object?>>[
    {
      'id': 'p1',
      'name': '本',
      'price': 1500,
      'category': 'books',
      'stock': 2,
      'description': 'desc',
    },
  ];

  test('JSONをProductに変換する', () async {
    final repository = ProductRepositoryImpl(FakeProductDataSource(json));
    final products = await repository.fetchProducts();
    expect(products.single.name, '本');
    expect(products.single.category, ProductCategory.books);
    expect(products.single.stock, 2);
  });

  test('2回目以降はキャッシュを返す', () async {
    final dataSource = FakeProductDataSource(json);
    final repository = ProductRepositoryImpl(dataSource);
    await repository.fetchProducts();
    await repository.fetchProducts();
    expect(dataSource.callCount, 1);

    await repository.fetchProducts(forceRefresh: true);
    expect(dataSource.callCount, 2);
  });

  test('同時呼び出しは1回のリクエストにまとめる', () async {
    final dataSource = FakeProductDataSource(json);
    final repository = ProductRepositoryImpl(dataSource);
    await Future.wait([repository.fetchProducts(), repository.fetchProducts()]);
    expect(dataSource.callCount, 1);
  });

  test('getProductは未取得なら取得してから返す', () async {
    final repository = ProductRepositoryImpl(FakeProductDataSource(json));
    expect(repository.cachedProduct('p1'), isNull);
    expect((await repository.getProduct('p1'))?.id, 'p1');
    expect(await repository.getProduct('unknown'), isNull);
  });

  test('モックAPIは10件・3カテゴリを返す', () async {
    final repository = ProductRepositoryImpl(
      const MockProductDataSource(delay: Duration.zero),
    );
    final products = await repository.fetchProducts();
    expect(products, hasLength(10));
    expect(
      products.map((p) => p.category).toSet(),
      ProductCategory.values.toSet(),
    );
    expect(products.map((p) => p.id).toSet(), hasLength(10));
  });
}
