import 'package:intl/intl.dart';

abstract final class ChartTime {
  static DateTime at(Duration span, double progress, {DateTime? now}) {
    return (now ?? DateTime.now()).subtract(span * (1 - progress));
  }

  static List<String> axis(Duration span, String locale, {DateTime? now}) {
    final pattern = switch (span.inDays) {
      <= 1 => 'HH:mm',
      <= 92 => 'd MMM',
      _ => 'MMM yyyy',
    };
    return [
      for (final progress in const [0.0, 0.5, 1.0])
        DateFormat(pattern, locale).format(at(span, progress, now: now)),
    ];
  }

  static String point(
    Duration span,
    double progress,
    String locale, {
    DateTime? now,
  }) {
    final pattern = switch (span.inDays) {
      <= 1 => 'HH:mm',
      <= 7 => 'd MMM, HH:mm',
      _ => 'd MMM yyyy',
    };
    return DateFormat(pattern, locale).format(at(span, progress, now: now));
  }
}
