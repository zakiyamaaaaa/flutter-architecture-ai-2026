import 'package:flutter/foundation.dart';

import '../../../../core/models/product.dart';
import '../../../cart/data/repositories/cart_repository.dart';
import '../../../cart/domain/cart_calculator.dart';
import '../../../favorites/data/repositories/favorites_repository.dart';
import '../../data/repositories/product_repository.dart';

/// 商品一覧画面の状態とイベント処理。
class ProductListViewModel extends ChangeNotifier {
  ProductListViewModel({
    required ProductRepository productRepository,
    required CartRepository cartRepository,
    required FavoritesRepository favoritesRepository,
    CartCalculator calculator = const CartCalculator(),
  }) : _productRepository = productRepository,
       _cartRepository = cartRepository,
       _favoritesRepository = favoritesRepository,
       _calculator = calculator {
    _cartRepository.addListener(_notify);
    _favoritesRepository.addListener(_notify);
  }

  final ProductRepository _productRepository;
  final CartRepository _cartRepository;
  final FavoritesRepository _favoritesRepository;
  final CartCalculator _calculator;

  bool _isLoading = false;
  String? _errorMessage;
  List<Product> _products = const [];
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Product> get products => _products;

  /// カートバッジに表示する総点数。
  int get cartItemCount =>
      _calculator.totalQuantity(_cartRepository.quantities.values);

  /// お気に入りバッジに表示する件数。
  int get favoriteCount => _favoritesRepository.productIds.length;

  bool isFavorite(String productId) =>
      _favoritesRepository.isFavorite(productId);

  void toggleFavorite(String productId) =>
      _favoritesRepository.toggle(productId);

  Future<void> load({bool forceRefresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      _products = await _productRepository.fetchProducts(
        forceRefresh: forceRefresh,
      );
    } on Object {
      _errorMessage = '商品の取得に失敗しました';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cartRepository.removeListener(_notify);
    _favoritesRepository.removeListener(_notify);
    super.dispose();
  }
}
