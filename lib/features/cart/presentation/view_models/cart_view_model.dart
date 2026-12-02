import 'package:flutter/foundation.dart';

import '../../../../core/models/cart_item.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../products/data/repositories/product_repository.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/repositories/coupon_repository.dart';
import '../../domain/cart_calculator.dart';
import '../../domain/cart_quantity_policy.dart';
import '../../domain/coupon.dart';

/// カート画面の状態とイベント処理。
///
/// カートの数量は CartRepository、商品情報は ProductRepository、
/// 適用中クーポンは CouponRepository を正とし、
/// 本クラスはそれらを結合した派生状態のみを公開する（独自コピーは持たない）。
class CartViewModel extends ChangeNotifier {
  CartViewModel({
    required ProductRepository productRepository,
    required CartRepository cartRepository,
    required CouponRepository couponRepository,
    CartCalculator calculator = const CartCalculator(),
    CartQuantityPolicy policy = const CartQuantityPolicy(),
    CouponPolicy couponPolicy = const CouponPolicy(),
  }) : _productRepository = productRepository,
       _cartRepository = cartRepository,
       _couponRepository = couponRepository,
       _calculator = calculator,
       _policy = policy,
       _couponPolicy = couponPolicy {
    _cartRepository.addListener(_onCartChanged);
    _couponRepository.addListener(_onCartChanged);
  }

  final ProductRepository _productRepository;
  final CartRepository _cartRepository;
  final CouponRepository _couponRepository;
  final CartCalculator _calculator;
  final CartQuantityPolicy _policy;
  final CouponPolicy _couponPolicy;

  bool _isLoading = false;
  String? _errorMessage;
  String? _couponInputError;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// 適用中のクーポンコード。
  String? get appliedCouponCode => _couponRepository.appliedCode;

  /// 直前の「適用」操作で発生したエラーメッセージ。
  String? get couponInputError => _couponInputError;

  /// 適用中クーポンがカート変更により条件を満たさなくなった場合の警告。
  String? get appliedCouponWarning {
    return switch (_appliedEvaluation) {
      CouponRejected(:final reason, :final coupon) => _rejectionMessage(
        reason,
        coupon,
      ),
      _ => null,
    };
  }

  /// 割引前金額。
  int get subtotalPrice => totalPrice;

  /// 割引額（クーポン未適用・条件未達の場合は0）。
  int get discountAmount => switch (_appliedEvaluation) {
    CouponAccepted(:final discount) => discount,
    _ => 0,
  };

  /// 最終支払金額。
  int get finalPrice => subtotalPrice - discountAmount;

  CouponEvaluation? get _appliedEvaluation {
    final code = _couponRepository.appliedCode;
    if (code == null) return null;
    return _couponPolicy.evaluate(
      code,
      items,
      usedCodes: _couponRepository.usedCodes,
    );
  }

  /// 入力されたクーポンコードを適用する。成功したら true を返す。
  bool applyCoupon(String input) {
    final evaluation = _couponPolicy.evaluate(
      input,
      items,
      usedCodes: _couponRepository.usedCodes,
    );
    switch (evaluation) {
      case CouponAccepted(:final coupon):
        _couponInputError = null;
        _couponRepository.apply(coupon.code);
        _notify();
        return true;
      case CouponRejected(:final reason, :final coupon):
        _couponInputError = _rejectionMessage(reason, coupon);
        _notify();
        return false;
    }
  }

  /// 適用中のクーポンを取り消す。
  void removeCoupon() {
    _couponInputError = null;
    _couponRepository.clearApplied();
    _notify();
  }

  String _rejectionMessage(CouponRejectionReason reason, Coupon? coupon) {
    return switch ((reason, coupon)) {
      (CouponRejectionReason.emptyCode, _) => 'クーポンコードを入力してください',
      (CouponRejectionReason.notFound, _) => '無効なクーポンコードです',
      (CouponRejectionReason.emptyCart, _) => 'カートに商品がありません',
      (
        CouponRejectionReason.belowMinimumTotal,
        PercentageCoupon(:final code, :final minimumTotal),
      ) =>
        '$codeはカートの合計金額が${formatPrice(minimumTotal)}以上の場合のみ利用できます',
      (CouponRejectionReason.noEligibleItems, Coupon(:final code)) =>
        '$codeの割引対象となる商品がカートにありません（書籍は対象外です）',
      (CouponRejectionReason.alreadyUsed, Coupon(:final code)) =>
        '$codeは初回利用時のみ有効です（利用済み）',
      _ => 'このクーポンは利用できません',
    };
  }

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
    _couponRepository.removeListener(_onCartChanged);
    super.dispose();
  }
}
