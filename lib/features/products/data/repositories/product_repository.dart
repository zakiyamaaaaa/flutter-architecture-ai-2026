import '../../../../core/models/product.dart';
import '../../../../core/models/product_category.dart';
import '../data_sources/product_data_source.dart';

/// 商品情報のSSOT（Single Source of Truth）。
abstract interface class ProductRepository {
  /// 商品一覧を取得する。取得済みの場合はキャッシュを返す。
  Future<List<Product>> fetchProducts({bool forceRefresh = false});

  /// IDで商品を取得する。必要に応じて一覧を取得する。
  Future<Product?> getProduct(String id);

  /// キャッシュ済みの商品を同期的に参照する。未取得なら null。
  Product? cachedProduct(String id);
}

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._dataSource);

  final ProductDataSource _dataSource;

  List<Product>? _cache;
  Map<String, Product> _byId = const {};
  Future<List<Product>>? _inFlight;

  @override
  Future<List<Product>> fetchProducts({bool forceRefresh = false}) {
    final cache = _cache;
    if (!forceRefresh && cache != null) {
      return Future.value(cache);
    }
    return _inFlight ??= _load().whenComplete(() => _inFlight = null);
  }

  Future<List<Product>> _load() async {
    final raw = await _dataSource.fetchProducts();
    final products = List<Product>.unmodifiable(raw.map(_fromJson));
    _cache = products;
    _byId = {for (final product in products) product.id: product};
    return products;
  }

  @override
  Future<Product?> getProduct(String id) async {
    final cached = cachedProduct(id);
    if (cached != null) return cached;
    await fetchProducts();
    return cachedProduct(id);
  }

  @override
  Product? cachedProduct(String id) => _byId[id];

  static Product _fromJson(Map<String, Object?> json) {
    return Product(
      id: json['id']! as String,
      name: json['name']! as String,
      price: json['price']! as int,
      category: ProductCategory.fromCode(json['category']! as String),
      stock: json['stock']! as int,
      description: (json['description'] as String?) ?? '',
    );
  }
}
