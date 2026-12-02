import 'package:flutter/foundation.dart';

import '../../../../core/models/cart_item.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../../data/repositories/cart_repository.dart';
import '../../domain/cart_calculator.dart';
import '../../domain/cart_quantity_policy.dart';

/// カート画面の状態とイベント処理。
///
/// カートの数量は CartRepository、商品情報は ProductRepository を正とし、
/// 本クラスはそれらを結合した派生状態のみを公開する（独自コピーは持たない）。
class CartViewModel extends ChangeNotifier {
  CartViewModel({
    required ProductRepository productRepository,
    required CartRepository cartRepository,
    CartCalculator calculator = const CartCalculator(),
    CartQuantityPolicy policy = const CartQuantityPolicy(),
  }) : _productRepository = productRepository,
       _cartRepository = cartRepository,
       _calculator = calculator,
       _policy = policy {
    _cartRepository.addListener(_onCartChanged);
  }

  final ProductRepository _productRepository;
  final CartRepository _cartRepository;
  final CartCalculator _calculator;
  final CartQuantityPolicy _policy;

  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// カート内の商品一覧（追加順）。
  List<CartItem> get items {
    return [
      for (final entry in _cartRepository.quantities.entries)
        if (_productRepository.cachedProduct(entry.key) case final product?)
          CartItem(product: product, quantity: entry.value),
    ];
  }

  bool get isEmpty => _cartRepository.quantities.isEmpty;

  int get totalPrice => _calculator.totalPrice(items);

  int get totalQuantity =>
      _calculator.totalQuantity(_cartRepository.quantities.values);

  int subtotalOf(CartItem item) => _calculator.subtotal(item);

  bool canIncrement(CartItem item) => _policy.canIncrement(item);

  bool canDecrement(CartItem item) => _policy.canDecrement(item);

  /// カート内商品の表示に必要な商品情報を用意する。
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      await _productRepository.fetchProducts();
    } on Object {
      _errorMessage = '商品情報の取得に失敗しました';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void increment(CartItem item) {
    if (!canIncrement(item)) return;
    _cartRepository.setQuantity(item.product.id, item.quantity + 1);
  }

  void decrement(CartItem item) {
    if (!canDecrement(item)) return;
    _cartRepository.setQuantity(item.product.id, item.quantity - 1);
  }

  void remove(CartItem item) => _cartRepository.remove(item.product.id);

  void _onCartChanged() => _notify();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _cartRepository.removeListener(_onCartChanged);
    super.dispose();
  }
}
