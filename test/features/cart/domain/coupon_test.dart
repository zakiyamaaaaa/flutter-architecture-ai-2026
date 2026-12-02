import 'package:flutter_architecture_ai/core/models/cart_item.dart';
import 'package:flutter_architecture_ai/core/models/product_category.dart';
import 'package:flutter_architecture_ai/features/cart/domain/coupon.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

CartItem _item(int price, ProductCategory category, {int quantity = 1}) {
  return CartItem(
    product: buildProduct(
      id: '$price-$category',
      price: price,
      category: category,
    ),
    quantity: quantity,
  );
}

void main() {
  const policy = CouponPolicy();

  CouponRejectionReason? reasonOf(CouponEvaluation e) =>
      e is CouponRejected ? e.reason : null;
  int? discountOf(CouponEvaluation e) =>
      e is CouponAccepted ? e.discount : null;

  group('入力チェック', () {
    test('空文字は emptyCode', () {
      expect(
        reasonOf(policy.evaluate('  ', [])),
        CouponRejectionReason.emptyCode,
      );
    });

    test('存在しないコードは notFound', () {
      final items = [_item(5000, ProductCategory.food)];
      expect(
        reasonOf(policy.evaluate('FOO', items)),
        CouponRejectionReason.notFound,
      );
    });

    test('大文字小文字・前後空白を無視する', () {
      final items = [_item(5000, ProductCategory.food)];
      expect(discountOf(policy.evaluate(' save10 ', items)), 500);
    });

    test('空のカートは emptyCart', () {
      expect(
        reasonOf(policy.evaluate('WELCOME500', [])),
        CouponRejectionReason.emptyCart,
      );
    });
  });

  group('SAVE10', () {
    test('合計3,000円ちょうどで10%割引', () {
      final items = [_item(3000, ProductCategory.food)];
      expect(discountOf(policy.evaluate('SAVE10', items)), 300);
    });

    test('合計2,999円は belowMinimumTotal', () {
      final items = [_item(2999, ProductCategory.food)];
      expect(
        reasonOf(policy.evaluate('SAVE10', items)),
        CouponRejectionReason.belowMinimumTotal,
      );
    });

    test('書籍は割引対象外（合計判定には含む）', () {
      final items = [
        _item(2500, ProductCategory.books),
        _item(1000, ProductCategory.electronics),
      ];
      expect(discountOf(policy.evaluate('SAVE10', items)), 100);
    });

    test('書籍のみのカートは noEligibleItems', () {
      final items = [_item(4000, ProductCategory.books)];
      expect(
        reasonOf(policy.evaluate('SAVE10', items)),
        CouponRejectionReason.noEligibleItems,
      );
    });

    test('1円未満は切り捨て', () {
      final items = [_item(3005, ProductCategory.food)];
      expect(discountOf(policy.evaluate('SAVE10', items)), 300);
    });

    test('数量を考慮する', () {
      final items = [_item(1500, ProductCategory.food, quantity: 2)];
      expect(discountOf(policy.evaluate('SAVE10', items)), 300);
    });
  });

  group('WELCOME500', () {
    test('初回は500円引き', () {
      final items = [_item(1000, ProductCategory.books)];
      expect(discountOf(policy.evaluate('WELCOME500', items)), 500);
    });

    test('合計が500円未満なら合計額まで', () {
      final items = [_item(300, ProductCategory.food)];
      expect(discountOf(policy.evaluate('WELCOME500', items)), 300);
    });

    test('利用済みなら alreadyUsed', () {
      final items = [_item(1000, ProductCategory.food)];
      expect(
        reasonOf(
          policy.evaluate('WELCOME500', items, usedCodes: {'WELCOME500'}),
        ),
        CouponRejectionReason.alreadyUsed,
      );
    });
  });
}
