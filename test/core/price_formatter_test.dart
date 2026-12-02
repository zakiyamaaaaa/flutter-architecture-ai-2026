import 'package:flutter_architecture_ai/core/utils/price_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('3桁区切りで円表示する', () {
    expect(formatPrice(0), '¥0');
    expect(formatPrice(999), '¥999');
    expect(formatPrice(1000), '¥1,000');
    expect(formatPrice(1234567), '¥1,234,567');
    expect(formatPrice(-1500), '-¥1,500');
  });
}
