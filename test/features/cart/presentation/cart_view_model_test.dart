import 'package:flutter_architecture_ai/core/models/product_category.dart';
import 'package:flutter_architecture_ai/features/cart/data/repositories/cart_repository.dart';
import 'package:flutter_architecture_ai/features/cart/data/repositories/coupon_repository.dart';
import 'package:flutter_architecture_ai/features/cart/presentation/view_models/cart_view_model.dart';
import 'package:flutter_architecture_ai/features/favorites/data/data_sources/favorites_data_source.dart';
import 'package:flutter_architecture_ai/features/favorites/data/repositories/favorites_repository.dart';
import 'package:flutter_architecture_ai/features/products/presentation/view_models/product_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_doubles.dart';

void main() {
  late FakeProductRepository productRepository;
  late InMemoryCartRepository cartRepository;
  late InMemoryCouponRepository couponRepository;
  late CartViewModel vm;

  setUp(() {
    productRepository = FakeProductRepository([
      buildProduct(id: 'a', price: 1000, stock: 3),
      buildProduct(id: 'b', price: 250, stock: 10),
      buildProduct(
        id: 'e',
        price: 2000,
        stock: 10,
        category: ProductCategory.electronics,
      ),
    ]);
    cartRepository = InMemoryCartRepository();
    couponRepository = InMemoryCouponRepository();
    vm = CartViewModel(
      productRepository: productRepository,
      cartRepository: cartRepository,
      couponRepository: couponRepository,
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
      favoritesRepository: FavoritesRepositoryImpl(
        InMemoryFavoritesDataSource(),
      ),
    );
    detail.addToCart();
    expect(vm.items.single.product.id, 'b');
    vm.increment(vm.items.single);
    expect(detail.quantityInCart, 2);
    detail.dispose();
  });

  group('クーポン', () {
    test('未適用時は割引0で最終支払金額＝割引前金額', () {
      cartRepository.add('e');
      expect(vm.subtotalPrice, 2000);
      expect(vm.discountAmount, 0);
      expect(vm.finalPrice, 2000);
    });

    test('SAVE10 を適用すると書籍以外の10%が割引される', () {
      cartRepository
        ..add('a') // 書籍 1000
        ..add('e', amount: 2); // 家電 4000
      expect(vm.applyCoupon(' save10 '), isTrue);
      expect(couponRepository.appliedCode, 'SAVE10');
      expect(vm.couponInputError, isNull);
      expect(vm.subtotalPrice, 5000);
      expect(vm.discountAmount, 400);
      expect(vm.finalPrice, 4600);
    });

    test('無効なコードはエラーメッセージを出し、適用状態を変えない', () {
      cartRepository.add('e', amount: 3);
      vm.applyCoupon('SAVE10');
      expect(vm.applyCoupon('INVALID'), isFalse);
      expect(vm.couponInputError, '無効なクーポンコードです');
      expect(couponRepository.appliedCode, 'SAVE10');
    });

    test('合計5,000円未満のSAVE10はエラーメッセージを出し、適用されない', () {
      cartRepository.add('e', amount: 2); // 家電 4000
      expect(vm.applyCoupon('SAVE10'), isFalse);
      expect(vm.couponInputError, 'SAVE10はカートの合計金額が¥5,000以上の場合のみ利用できます');
      expect(couponRepository.appliedCode, isNull);
      expect(vm.discountAmount, 0);
    });

    test('適用後に条件を満たさなくなると割引が外れ警告が出る', () {
      cartRepository.add('e', amount: 3);
      vm.applyCoupon('SAVE10');
      expect(vm.discountAmount, 600);

      cartRepository.setQuantity('e', 2);
      expect(vm.discountAmount, 0);
      expect(vm.finalPrice, 4000);
      expect(vm.appliedCouponWarning, contains('¥5,000以上'));

      cartRepository.setQuantity('e', 3);
      expect(vm.discountAmount, 600);
      expect(vm.appliedCouponWarning, isNull);
    });

    test('WELCOME500 は初回のみ500円引き', () {
      cartRepository.add('e');
      expect(vm.applyCoupon('WELCOME500'), isTrue);
      expect(vm.finalPrice, 1500);

      couponRepository.markUsed('WELCOME500');
      expect(vm.discountAmount, 0);
      expect(vm.appliedCouponWarning, contains('初回利用時のみ'));

      vm.removeCoupon();
      expect(vm.applyCoupon('WELCOME500'), isFalse);
      expect(vm.couponInputError, contains('初回利用時のみ'));
    });

    test('クーポンを取り消せる', () {
      cartRepository.add('e', amount: 3);
      expect(vm.applyCoupon('SAVE10'), isTrue);
      vm.removeCoupon();
      expect(vm.appliedCouponCode, isNull);
      expect(vm.discountAmount, 0);
    });
  });
}
