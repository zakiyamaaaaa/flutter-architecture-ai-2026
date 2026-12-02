import '../../../core/models/cart_item.dart';

/// カートの金額・数量計算ルール（Flutter非依存の純粋Dart）。
class CartCalculator {
  const CartCalculator();

  /// 1行あたりの小計。
  int subtotal(CartItem item) => item.product.price * item.quantity;

  /// カート全体の合計金額。
  int totalPrice(Iterable<CartItem> items) =>
      items.fold(0, (sum, item) => sum + subtotal(item));

  /// カート内の総点数。
  int totalQuantity(Iterable<int> quantities) =>
      quantities.fold(0, (sum, quantity) => sum + quantity);
}
