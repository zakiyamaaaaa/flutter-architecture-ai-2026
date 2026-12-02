import 'package:flutter_architecture_ai/features/cart/data/repositories/cart_repository.dart';
import 'package:flutter_architecture_ai/features/cart/presentation/view_models/cart_view_model.dart';
import 'package:flutter_architecture_ai/features/products/presentation/view_models/product_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

void main() {
  late FakeProductRepository productRepository;
  late InMemoryCartRepository cartRepository;
  late CartViewModel vm;

  setUp(() {
    productRepository = FakeProductRepository([
      buildProduct(id: 'a', price: 1000, stock: 3),
      buildProduct(id: 'b', price: 250, stock: 10),
    ]);
    cartRepository = InMemoryCartRepository();
    vm = CartViewModel(
      productRepository: productRepository,
      cartRepository: cartRepository,
    );
  });

  tearDown(() => vm.dispose());

  test('空のカート', () {
    expect(vm.isEmpty, isTrue);
    expect(vm.items, isEmpty);
    expect(vm.totalPrice, 0);
  });

  test('カートの中身と合計金額を商品情報と結合して返す', () {
    cartRepository
      ..add('a', amount: 2)
      ..add('b', amount: 4);
    expect(vm.items.map((i) => (i.product.id, i.quantity)), [
      ('a', 2),
      ('b', 4),
    ]);
    expect(vm.totalPrice, 3000);
    expect(vm.totalQuantity, 6);
  });

  test('数量を増減できる（在庫上限・下限1を守る）', () {
    cartRepository.add('a', amount: 2);
    vm.increment(vm.items.single);
    expect(cartRepository.quantityOf('a'), 3);
    expect(vm.canIncrement(vm.items.single), isFalse);
    vm.increment(vm.items.single);
    expect(cartRepository.quantityOf('a'), 3);

    vm.decrement(vm.items.single);
    vm.decrement(vm.items.single);
    expect(cartRepository.quantityOf('a'), 1);
    expect(vm.canDecrement(vm.items.single), isFalse);
    vm.decrement(vm.items.single);
    expect(cartRepository.quantityOf('a'), 1);
  });

  test('削除できる', () {
    cartRepository
      ..add('a')
      ..add('b');
    vm.remove(vm.items.first);
    expect(vm.items.single.product.id, 'b');
    expect(vm.totalPrice, 250);
  });

  test('リポジトリ変更で通知される', () {
    var notified = 0;
    vm.addListener(() => notified++);
    cartRepository.add('a');
    expect(notified, 1);
  });

  test('SSOT: 詳細画面での追加がカート画面に即座に反映される', () {
    final detail = ProductDetailViewModel(
      productId: 'b',
      productRepository: productRepository,
      cartRepository: cartRepository,
    );
    detail.addToCart();
    expect(vm.items.single.product.id, 'b');
    vm.increment(vm.items.single);
    expect(detail.quantityInCart, 2);
    detail.dispose();
  });
}
