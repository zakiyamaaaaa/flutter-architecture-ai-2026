import 'package:flutter_architecture_ai/core/models/product.dart';
import 'package:flutter_architecture_ai/core/models/product_category.dart';
import 'package:flutter_architecture_ai/features/products/data/data_sources/product_data_source.dart';
import 'package:flutter_architecture_ai/features/products/data/repositories/product_repository.dart';

Product buildProduct({
  String id = 'p1',
  String name = 'テスト商品',
  int price = 1000,
  ProductCategory category = ProductCategory.books,
  int stock = 5,
}) {
  return Product(
    id: id,
    name: name,
    price: price,
    category: category,
    stock: stock,
  );
}

/// 呼び出し回数を記録し、任意で失敗させられるデータソース。
class FakeProductDataSource implements ProductDataSource {
  FakeProductDataSource(this.response);

  List<Map<String, Object?>> response;
  int callCount = 0;
  bool shouldFail = false;

  @override
  Future<List<Map<String, Object?>>> fetchProducts() async {
    callCount++;
    if (shouldFail) throw Exception('network error');
    return response;
  }
}

/// メモリ上の商品リストを返すRepository。
class FakeProductRepository implements ProductRepository {
  FakeProductRepository(this.products);

  final List<Product> products;
  bool loaded = true;
  bool shouldFail = false;

  @override
  Future<List<Product>> fetchProducts({bool forceRefresh = false}) async {
    if (shouldFail) throw Exception('network error');
    loaded = true;
    return products;
  }

  @override
  Future<Product?> getProduct(String id) async {
    await fetchProducts();
    return cachedProduct(id);
  }

  @override
  Product? cachedProduct(String id) {
    if (!loaded) return null;
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }
}
