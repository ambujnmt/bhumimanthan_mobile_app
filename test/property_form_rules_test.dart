import 'package:bhumi_manthan/views/seller_broker_app/screens/add_property_screen/property_form_rules.dart';
import 'package:flutter_test/flutter_test.dart';

ApField _field(String name) =>
    apSections.expand((e) => e.fields).firstWhere((e) => e.name == name);

void main() {
  test('PG is rent only and asks PG details', () {
    final rules = PropertyFormRules.resolve(
      categorySlug: 'rental',
      subSlug: 'pg',
      listingType: 'Sale',
    );
    expect(rules.listingType, 'Rent');
    expect(rules.labelFor(_field('price')), 'Monthly Rent (₹)');
    expect(rules.isRequired(_field('pg_gender')), isTrue);
    expect(rules.isRequired(_field('security_deposit')), isTrue);
    expect(rules.isVisible('ownership'), isFalse);
  });

  test('plot for sale hides building details', () {
    final rules = PropertyFormRules.resolve(
      categorySlug: 'residential',
      subSlug: 'plot',
    );
    expect(rules.isRequired(_field('plot_area')), isTrue);
    expect(rules.isVisible('bedrooms'), isFalse);
    expect(rules.statusOptions.first, 'Ready to Register');
  });

  test('RERA number', () {
    expect(reraError(''), isEmpty);
    expect(reraError('RC/REP/HARERA/GGM/2019/45'), isEmpty);
    expect(reraError('ABCDEF'), isNotEmpty);
    expect(reraError('A1'), isNotEmpty);
    expect(sanitizeRera(' up#rera12'), 'UPRERA12');
  });

  test('description becomes escaped HTML paragraphs', () {
    expect(descriptionToHtml('a < b\n\nc'), '<p>a &lt; b</p><p>c</p>');
  });

  test('saved values are readable while editing', () {
    expect(descriptionToText('<p>a &lt; b</p><p>c<br>d</p>'), 'a < b\nc\nd');
    expect(trimDecimals('15000.00'), '15000');
    expect(trimDecimals('15000.50'), '15000.5');
    expect(trimDecimals('100'), '100');
  });
}
