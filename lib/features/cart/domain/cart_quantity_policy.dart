import '../../../core/models/cart_item.dart';
import '../../../core/models/product.dart';

/// カート数量のバリデーションルール（Flutter非依存の純粋Dart）。
///
/// - 数量は1以上、在庫数以下でなければならない。
/// - 数量を0にしたい場合は「削除」操作を用いる。
class CartQuantityPolicy {
  const CartQuantityPolicy();

  static const int minQuantity = 1;

  /// [currentQuantity] 個カートにある商品へ、さらに [amount] 個追加できるか。
  bool canAdd(Product product, {required int currentQuantity, int amount = 1}) {
    if (amount <= 0) return false;
    return currentQuantity + amount <= product.stock;
  }

  bool canIncrement(CartItem item) =>
      canAdd(item.product, currentQuantity: item.quantity);

  bool canDecrement(CartItem item) => item.quantity > minQuantity;

  /// 数量を許容範囲 [minQuantity, 在庫数] に収める。
  int clamp(Product product, int quantity) {
    if (product.stock < minQuantity) return 0;
    return quantity.clamp(minQuantity, product.stock);
  }
}
