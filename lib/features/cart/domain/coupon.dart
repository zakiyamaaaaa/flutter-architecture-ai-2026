import '../../../core/models/cart_item.dart';
import '../../../core/models/product_category.dart';

/// クーポンの定義（Flutter非依存の純粋Dart）。
sealed class Coupon {
  const Coupon({required this.code});

  /// 大文字で正規化されたクーポンコード。
  final String code;
}

/// 合計金額が一定以上の場合に、対象商品の小計へ割合割引を適用するクーポン。
class PercentageCoupon extends Coupon {
  const PercentageCoupon({
    required super.code,
    required this.percent,
    required this.minimumTotal,
    this.excludedCategories = const {},
  });

  /// 割引率（%）。
  final int percent;

  /// 適用に必要なカート合計金額（円、割引対象外商品も含む）。
  final int minimumTotal;

  /// 割引対象外のカテゴリ。
  final Set<ProductCategory> excludedCategories;
}

/// 固定額を値引きするクーポン。
class FixedAmountCoupon extends Coupon {
  const FixedAmountCoupon({
    required super.code,
    required this.amount,
    this.firstUseOnly = false,
  });

  /// 値引き額（円）。
  final int amount;

  /// 初回利用時のみ有効か。
  final bool firstUseOnly;
}

/// クーポンを適用できなかった理由。
enum CouponRejectionReason {
  /// コードが未入力。
  emptyCode,

  /// 存在しないコード。
  notFound,

  /// カートが空。
  emptyCart,

  /// 合計金額が最低金額に満たない。
  belowMinimumTotal,

  /// 割引対象の商品がカートにない。
  noEligibleItems,

  /// 初回限定クーポンを既に利用済み。
  alreadyUsed,
}

/// クーポン評価結果。
sealed class CouponEvaluation {
  const CouponEvaluation();
}

/// 適用可能。
class CouponAccepted extends CouponEvaluation {
  const CouponAccepted({required this.coupon, required this.discount});

  final Coupon coupon;

  /// 割引額（円、0以上かつ合計金額以下）。
  final int discount;
}

/// 適用不可。
class CouponRejected extends CouponEvaluation {
  const CouponRejected({required this.reason, this.coupon});

  final CouponRejectionReason reason;

  /// 対象のクーポン（存在しないコードの場合は null）。
  final Coupon? coupon;
}

/// クーポンの検索・適用条件判定・割引額計算を行うルール。
class CouponPolicy {
  const CouponPolicy({this.coupons = defaultCoupons});

  static const defaultCoupons = <Coupon>[
    PercentageCoupon(
      code: 'SAVE10',
      percent: 10,
      minimumTotal: 3000,
      excludedCategories: {ProductCategory.books},
    ),
    FixedAmountCoupon(code: 'WELCOME500', amount: 500, firstUseOnly: true),
  ];

  final List<Coupon> coupons;

  /// 入力文字列を比較用に正規化する（前後空白除去・大文字化）。
  static String normalize(String input) => input.trim().toUpperCase();

  Coupon? find(String input) {
    final code = normalize(input);
    for (final coupon in coupons) {
      if (coupon.code == code) return coupon;
    }
    return null;
  }

  /// [input] のクーポンを [items] に適用した場合の結果を返す。
  ///
  /// [usedCodes] は利用済みクーポンコード（正規化済み）の集合。
  CouponEvaluation evaluate(
    String input,
    Iterable<CartItem> items, {
    Set<String> usedCodes = const {},
  }) {
    if (normalize(input).isEmpty) {
      return const CouponRejected(reason: CouponRejectionReason.emptyCode);
    }
    final coupon = find(input);
    if (coupon == null) {
      return const CouponRejected(reason: CouponRejectionReason.notFound);
    }
    final total = _total(items);
    if (total <= 0) {
      return CouponRejected(
        reason: CouponRejectionReason.emptyCart,
        coupon: coupon,
      );
    }
    switch (coupon) {
      case PercentageCoupon():
        if (total < coupon.minimumTotal) {
          return CouponRejected(
            reason: CouponRejectionReason.belowMinimumTotal,
            coupon: coupon,
          );
        }
        final eligible = _total(
          items.where(
            (item) =>
                !coupon.excludedCategories.contains(item.product.category),
          ),
        );
        if (eligible <= 0) {
          return CouponRejected(
            reason: CouponRejectionReason.noEligibleItems,
            coupon: coupon,
          );
        }
        // 1円未満は切り捨て。
        return CouponAccepted(
          coupon: coupon,
          discount: eligible * coupon.percent ~/ 100,
        );
      case FixedAmountCoupon():
        if (coupon.firstUseOnly && usedCodes.contains(coupon.code)) {
          return CouponRejected(
            reason: CouponRejectionReason.alreadyUsed,
            coupon: coupon,
          );
        }
        // 支払金額がマイナスにならないよう合計金額を上限とする。
        return CouponAccepted(
          coupon: coupon,
          discount: coupon.amount < total ? coupon.amount : total,
        );
    }
  }

  int _total(Iterable<CartItem> items) =>
      items.fold(0, (sum, item) => sum + item.product.price * item.quantity);
}
