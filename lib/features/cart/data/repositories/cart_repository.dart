import 'package:flutter/foundation.dart';

/// カートの中身のSSOT（Single Source of Truth）。
///
/// 商品ID→数量のみを保持し、商品情報そのものは ProductRepository を正とする。
/// 変更時はリスナーへ通知する。
abstract interface class CartRepository implements Listenable {
  /// 追加順を保持した、商品ID→数量の読み取り専用マップ。
  Map<String, int> get quantities;

  int quantityOf(String productId);

  /// 指定商品の数量を [amount] だけ増やす（未登録なら新規追加）。
  void add(String productId, {int amount = 1});

  /// 指定商品の数量を設定する。0以下の場合は削除する。
  void setQuantity(String productId, int quantity);

  void remove(String productId);

  void clear();
}

/// メモリ上でカートを管理する実装。
class InMemoryCartRepository extends ChangeNotifier implements CartRepository {
  final Map<String, int> _quantities = {};

  @override
  Map<String, int> get quantities => Map.unmodifiable(_quantities);

  @override
  int quantityOf(String productId) => _quantities[productId] ?? 0;

  @override
  void add(String productId, {int amount = 1}) {
    if (amount <= 0) return;
    _quantities[productId] = quantityOf(productId) + amount;
    notifyListeners();
  }

  @override
  void setQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      remove(productId);
      return;
    }
    if (_quantities[productId] == quantity) return;
    _quantities[productId] = quantity;
    notifyListeners();
  }

  @override
  void remove(String productId) {
    if (_quantities.remove(productId) != null) {
      notifyListeners();
    }
  }

  @override
  void clear() {
    if (_quantities.isEmpty) return;
    _quantities.clear();
    notifyListeners();
  }
}
