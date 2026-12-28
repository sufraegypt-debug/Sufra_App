import 'package:flutter_test/flutter_test.dart';

import 'package:sufra_app/core/network/money_parser.dart';

void main() {
  group('MoneyParser', () {
    test('parses JSON number 110', () {
      expect(MoneyParser.parse(110), 110.0);
      expect(MoneyParser.parseOrZero(110), 110.0);
    });

    test('parses Prisma Decimal string "110"', () {
      expect(MoneyParser.parse('110'), 110.0);
      expect(MoneyParser.parse('110.50'), 110.5);
      expect(MoneyParser.parseInt('135'), 135);
    });

    test('returns null for null and invalid values', () {
      expect(MoneyParser.parse(null), isNull);
      expect(MoneyParser.parseOrZero(null), 0.0);
      expect(MoneyParser.parse(''), isNull);
      expect(MoneyParser.parse('abc'), isNull);
    });
  });
}
