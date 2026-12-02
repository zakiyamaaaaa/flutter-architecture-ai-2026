import 'package:flutter/foundation.dart';

/// クーポン状態のSSOT。
///
/// 現在カートに適用中のクーポンコードと、利用済み（注文で使用済み）の
/// クーポンコードを保持する。変更時はリスナーへ通知する。
abstract interface class CouponRepository implements Listenable {
  /// 適用中のクーポンコード（未適用なら null）。
  String? get appliedCode;

  /// 利用済みクーポンコードの読み取り専用集合。
  Set<String> get usedCodes;

  void apply(String code);

  void clearApplied();

  /// クーポンを利用済みとして記録する（注文確定時に呼び出す想定）。
  void markUsed(String code);
}

/// メモリ上でクーポン状態を管理する実装。
class InMemoryCouponRepository extends ChangeNotifier
    implements CouponRepository {
  InMemoryCouponRepository({Set<String> usedCodes = const {}})
    : _usedCodes = {...usedCodes};

  String? _appliedCode;
  final Set<String> _usedCodes;

  @override
  String? get appliedCode => _appliedCode;

  @override
  Set<String> get usedCodes => Set.unmodifiable(_usedCodes);

  @override
  void apply(String code) {
    if (_appliedCode == code) return;
    _appliedCode = code;
    notifyListeners();
  }

  @override
  void clearApplied() {
    if (_appliedCode == null) return;
    _appliedCode = null;
    notifyListeners();
  }

  @override
  void markUsed(String code) {
    if (_usedCodes.add(code)) notifyListeners();
  }
}
