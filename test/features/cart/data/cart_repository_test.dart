import 'package:flutter_architecture_ai/features/cart/data/repositories/cart_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryCartRepository repository;
  late int notifyCount;

  setUp(() {
    repository = InMemoryCartRepository();
    notifyCount = 0;
    repository.addListener(() => notifyCount++);
  });

  test('追加で数量が加算され、通知される', () {
    repository.add('a');
    repository.add('a', amount: 2);
    expect(repository.quantityOf('a'), 3);
    expect(notifyCount, 2);
  });

  test('追加順が保持される', () {
    repository
      ..add('b')
      ..add('a')
      ..add('b');
    expect(repository.quantities.keys, ['b', 'a']);
  });

  test('setQuantityで0以下にすると削除される', () {
    repository.add('a', amount: 2);
    repository.setQuantity('a', 0);
    expect(repository.quantities, isEmpty);
  });

  test('変化のない操作は通知しない', () {
    repository.add('a');
    notifyCount = 0;
    repository
      ..setQuantity('a', 1)
      ..remove('missing')
      ..add('a', amount: 0);
    expect(notifyCount, 0);
  });

  test('quantitiesは外部から変更できない', () {
    repository.add('a');
    expect(() => repository.quantities['a'] = 10, throwsUnsupportedError);
  });

  test('clearで空になる', () {
    repository
      ..add('a')
      ..add('b')
      ..clear();
    expect(repository.quantities, isEmpty);
  });
}
