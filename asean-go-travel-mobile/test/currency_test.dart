import 'package:asean_go_travel/ui/currency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const thb = {'code': 'THB', 'symbol': '฿', 'decimals': 0, 'rate': 8.13};
  const idr = {'code': 'IDR', 'symbol': 'Rp', 'decimals': 0, 'rate': 4401.59};
  const sgd = {'code': 'SGD', 'symbol': r'S$', 'decimals': 2, 'rate': 0.30983};
  const myr = {'code': 'MYR', 'symbol': 'RM', 'decimals': 2, 'rate': 1};

  test('numbers get thousands separators', () {
    expect(groupedNumber(1234567.5, 2), '1,234,567.50');
    expect(groupedNumber(999, 0), '999');
    expect(groupedNumber(1000, 0), '1,000');
  });

  test('RM amounts convert to the visited country money', () {
    expect(localMoney('1265.00', thb), '≈ ฿ 10,284');
    expect(localMoney('510.00', idr), '≈ Rp 2,244,811');
    expect(localMoney('100', sgd), r'≈ S$ 30.98');
  });

  test('no conversion for ringgit, missing data or bad amounts', () {
    expect(localMoney('100', myr), isNull);
    expect(localMoney('100', null), isNull);
    expect(localMoney('abc', thb), isNull);
    expect(moneyWithLocal('100.00', myr), 'RM 100.00');
    expect(moneyWithLocal('100.00', thb), 'RM 100.00\n≈ ฿ 813');
  });

  test('rate label', () {
    expect(rateLabel(thb), 'RM 1 ≈ ฿ 8.13');
    expect(rateLabel(idr), 'RM 1 ≈ Rp 4,402');
  });
}
