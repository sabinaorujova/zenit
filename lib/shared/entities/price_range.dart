enum PriceRange {
  day(Duration(days: 1)),
  week(Duration(days: 7)),
  month(Duration(days: 30)),
  year(Duration(days: 365));

  const PriceRange(this.span);

  final Duration span;
}
