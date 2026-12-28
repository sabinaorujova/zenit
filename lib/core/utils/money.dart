abstract final class Money {
  static String usd(double value, {int decimals = 2}) {
    final parts = value.abs().toStringAsFixed(decimals).split('.');
    final whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    final fraction = parts.length > 1 ? '.${parts.last}' : '';
    return '${value < 0 ? '-' : ''}\$$whole$fraction';
  }

  static String price(double value) => usd(value, decimals: value < 10 ? 4 : 2);

  static String signed(double value) => '${value >= 0 ? '+' : ''}${usd(value)}';

  static String typed(String input) {
    final parts = (input.isEmpty ? '0' : input).split('.');
    final whole = usd(double.parse(parts.first), decimals: 0);
    return parts.length > 1 ? '$whole.${parts.last}' : whole;
  }

  static String percent(double value) => value.abs() < 0.005
      ? '0.00%'
      : '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';

  static String quantity(double value) =>
      value.toStringAsFixed(value >= 100 ? 2 : 5);
}
