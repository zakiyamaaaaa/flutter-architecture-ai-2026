/// 画面遷移のルート名。
abstract final class AppRoutes {
  static const productList = '/';

  /// arguments に商品ID（String）を渡す。
  static const productDetail = '/product';
  static const cart = '/cart';
  static const favorites = '/favorites';
}
