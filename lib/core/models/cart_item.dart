import 'product.dart';

/// カート内の1行（商品と数量の組）を表す不変モデル。
///
/// カートの「正」は CartRepository が保持する商品ID→数量のマップであり、
/// 本モデルは商品情報と結合した読み取り専用の派生ビューとして扱う。
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CartItem &&
            other.product == product &&
            other.quantity == quantity;
  }

  @override
  int get hashCode => Object.hash(product, quantity);

  @override
  String toString() => 'CartItem(product: ${product.id}, quantity: $quantity)';
}
