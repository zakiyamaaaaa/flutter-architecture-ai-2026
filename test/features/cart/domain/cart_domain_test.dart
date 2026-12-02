import 'package:flutter_architecture_ai/core/models/cart_item.dart';
import 'package:flutter_architecture_ai/features/cart/domain/cart_calculator.dart';
import 'package:flutter_architecture_ai/features/cart/domain/cart_quantity_policy.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

void main() {
  group('CartCalculator', () {
    const calculator = CartCalculator();

    test('小計は 価格 × 数量', () {
      final item = CartItem(product: buildProduct(price: 1200), quantity: 3);
      expect(calculator.subtotal(item), 3600);
    });

    test('合計金額は各小計の和', () {
      final items = [
        CartItem(product: buildProduct(id: 'a', price: 1000), quantity: 2),
        CartItem(product: buildProduct(id: 'b', price: 350), quantity: 1),
      ];
      expect(calculator.totalPrice(items), 2350);
    });

    test('空のカートは合計0', () {
      expect(calculator.totalPrice(const []), 0);
      expect(calculator.totalQuantity(const []), 0);
    });

    test('総点数は数量の和', () {
      expect(calculator.totalQuantity([2, 3, 1]), 6);
    });
  });

  group('CartQuantityPolicy', () {
    const policy = CartQuantityPolicy();

    test('在庫数までは追加できる', () {
      final product = buildProduct(stock: 3);
      expect(policy.canAdd(product, currentQuantity: 2), isTrue);
      expect(policy.canAdd(product, currentQuantity: 3), isFalse);
    });

    test('在庫0は追加できない', () {
      expect(
        policy.canAdd(buildProduct(stock: 0), currentQuantity: 0),
        isFalse,
      );
    });

    test('0以下の追加数は不可', () {
      expect(
        policy.canAdd(buildProduct(), currentQuantity: 0, amount: 0),
        isFalse,
      );
    });

    test('数量1では減らせない（削除操作を使う）', () {
      final product = buildProduct(stock: 5);
      expect(
        policy.canDecrement(CartItem(product: product, quantity: 1)),
        isFalse,
      );
      expect(
        policy.canDecrement(CartItem(product: product, quantity: 2)),
        isTrue,
      );
    });

    test('在庫上限では増やせない', () {
      final product = buildProduct(stock: 2);
      expect(
        policy.canIncrement(CartItem(product: product, quantity: 2)),
        isFalse,
      );
    });

    test('clampは1〜在庫数に収める', () {
      final product = buildProduct(stock: 4);
      expect(policy.clamp(product, 0), 1);
      expect(policy.clamp(product, 10), 4);
      expect(policy.clamp(buildProduct(stock: 0), 3), 0);
    });
  });
}
