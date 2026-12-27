import 'package:flutter/foundation.dart';

import '../../../../core/models/product.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../../data/repositories/favorites_repository.dart';

/// お気に入り一覧画面の状態とイベント処理。
///
/// お気に入り状態・商品情報はそれぞれの Repository を正とし、
/// 本クラスでは表示用に都度組み合わせるだけでコピーを保持しない。
class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel({
    required ProductRepository productRepository,
    required FavoritesRepository favoritesRepository,
  }) : _productRepository = productRepository,
       _favoritesRepository = favoritesRepository {
    _favoritesRepository.addListener(_notify);
  }

  final ProductRepository _productRepository;
  final FavoritesRepository _favoritesRepository;

  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// お気に入り登録順の商品一覧。商品情報が未取得・削除済みのものは除外する。
  List<Product> get favoriteProducts => _favoritesRepository.productIds
      .map(_productRepository.cachedProduct)
      .nonNulls
      .toList(growable: false);

  void toggleFavorite(String productId) =>
      _favoritesRepository.toggle(productId);

  /// お気に入り表示に必要な商品情報を取得する。
  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    _notify();
    try {
      await _productRepository.fetchProducts();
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
    _favoritesRepository.removeListener(_notify);
    super.dispose();
  }
}
