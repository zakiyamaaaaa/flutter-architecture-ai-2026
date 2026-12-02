import 'product_category.dart';

/// 商品を表す不変モデル。
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
    this.description = '',
  });

  final String id;
  final String name;

  /// 税込価格（円）。
  final int price;
  final ProductCategory category;

  /// 在庫数。
  final int stock;
  final String description;

  bool get isInStock => stock > 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Product &&
            other.id == id &&
            other.name == name &&
            other.price == price &&
            other.category == category &&
            other.stock == stock &&
            other.description == description;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, price, category, stock, description);

  @override
  String toString() =>
      'Product(id: $id, name: $name, price: $price, '
      'category: ${category.code}, stock: $stock)';
}
