import 'package:flutter_architecture_ai/features/cart/data/repositories/coupon_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('適用・取消・利用済み記録で通知される', () {
    final repo = InMemoryCouponRepository();
    var notified = 0;
    repo.addListener(() => notified++);

    repo.apply('SAVE10');
    repo.apply('SAVE10'); // 同値は通知しない
    expect(repo.appliedCode, 'SAVE10');
    expect(notified, 1);

    repo.clearApplied();
    repo.clearApplied();
    expect(repo.appliedCode, isNull);
    expect(notified, 2);

    repo.markUsed('WELCOME500');
    repo.markUsed('WELCOME500');
    expect(repo.usedCodes, {'WELCOME500'});
    expect(notified, 3);
  });

  test('usedCodes は外部から変更できない', () {
    final repo = InMemoryCouponRepository();
    expect(() => repo.usedCodes.add('X'), throwsUnsupportedError);
  });
}
