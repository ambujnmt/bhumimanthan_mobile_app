import 'package:bhumi_manthan/services/global_services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatShortPrice shows lakh and crore', () {
    const prices = {
      null: '₹0',
      '': '₹0',
      '0': '₹0',
      '4787.00': '₹4,787',
      '15000.00': '₹15,000',
      99999: '₹99,999',
      100000: '₹1 L',
      '102000.00': '₹1.02 L',
      '4200000.00': '₹42 L',
      '7550000.00': '₹75.5 L',
      9999999: '₹1 Cr',
      10000000: '₹1 Cr',
      '10545000.00': '₹1.05 Cr',
      '26000000.00': '₹2.6 Cr',
      '115000000.00': '₹11.5 Cr',
      12500000000: '₹1,250 Cr',
    };
    prices.forEach((price, text) => expect(formatShortPrice(price), text));
  });

  test('formatProjectPrice shows Price on Request without a price', () {
    for (final price in [null, '', 'null', '0', '0.00', 0]) {
      expect(formatProjectPrice(price), 'Price on Request');
    }
    expect(formatProjectPrice('4200000.00'), '₹42 L');
  });
}
