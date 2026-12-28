/// Tolerant money parser (§7.6).
/// Products, cart and pricing return JSON numbers; customer order endpoints
/// return Prisma Decimals as strings ("135"). Never cast money with `as double`.
abstract final class MoneyParser {
  static double? parse(Object? value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;
      return double.tryParse(trimmed);
    }
    return null;
  }

  static double parseOrZero(Object? value) => parse(value) ?? 0;

  static int? parseInt(Object? value) {
    final parsed = parse(value);
    return parsed?.round();
  }

  static String format(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';
}
