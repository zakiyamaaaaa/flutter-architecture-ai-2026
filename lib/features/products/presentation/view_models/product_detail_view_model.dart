import 'package:flutter/foundation.dart';

import '../../../../core/models/product.dart';
import '../../../cart/data/repositories/cart_repository.dart';
import '../../../cart/domain/cart_calculator.dart';
import '../../../cart/domain/cart_quantity_policy.dart';
import '../../../favorites/data/repositories/favorites_repository.dart';
import '../../data/repositories/product_repository.dart';

/// 「カートに追加」ボタンの状態。
enum AddToCartAvailability { available, outOfStock, limitReached }

/// 商品詳細画面の状態とイベント処理。
class ProductDetailViewModel extends ChangeNotifier {
  ProductDetailViewModel({
    required this.productId,
    required ProductRepository productRepository,
    required CartRepository cartRepository,
    required FavoritesRepository favoritesRepository,
    CartCalculator calculator = const CartCalculator(),
    CartQuantityPolicy policy = const CartQuantityPolicy(),
  }) : _productRepository = productRepository,
       _cartRepository = cartRepository,
       _favoritesRepository = favoritesRepository,
       _calculator = calculator,
       _policy = policy {
    _product = _productRepository.cachedProduct(productId);
    _cartRepository.addListener(_notify);
    _favoritesRepository.addListener(_notify);
  }

  final String productId;
  final ProductRepository _productRepository;
  final CartRepository _cartRepository;
  final FavoritesRepository _favoritesRepository;
  final CartCalculator _calculator;
  final CartQuantityPolicy _policy;

  Product? _product;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  Product? get product => _product;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get quantityInCart => _cartRepository.quantityOf(productId);

  int get cartItemCount =>
      _calculator.totalQuantity(_cartRepository.quantities.values);

  bool get isFavorite => _favoritesRepository.isFavorite(productId);

  void toggleFavorite() => _favoritesRepository.toggle(productId);

  AddToCartAvailability get addToCartAvailability {
    final product = _product;
    if (product == null || !product.isInStock) {
      return AddToCartAvailability.outOfStock;
    }
    return _policy.canAdd(product, currentQuantity: quantityInCart)
        ? AddToCartAvailability.available
        : AddToCartAvailability.limitReached;
  }

  /// 商品情報がキャッシュに無い場合に取得する。
  Future<void> load() async {
    if (_product != null || _isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      _product = await _productRepository.getProduct(productId);
      if (_product == null) _errorMessage = '商品が見つかりません';
    } on Object {
      _errorMessage = '商品の取得に失敗しました';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// カートに1点追加する。追加できた場合 true。
  bool addToCart() {
    if (addToCartAvailability != AddToCartAvailability.available) {
      return false;
    }
    _cartRepository.add(productId);
    return true;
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
