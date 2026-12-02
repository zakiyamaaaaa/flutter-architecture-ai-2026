/// 商品カテゴリ。
enum ProductCategory {
  electronics(code: 'electronics', label: '家電'),
  food(code: 'food', label: '食品'),
  books(code: 'books', label: '書籍');

  const ProductCategory({required this.code, required this.label});

  /// API上の識別子。
  final String code;

  /// 表示名。
  final String label;

  static ProductCategory fromCode(String code) {
    return ProductCategory.values.firstWhere(
      (category) => category.code == code,
      orElse: () => throw ArgumentError.value(code, 'code', 'Unknown category'),
    );
  }
}
