enum TourStyle {
  vorstieg('Vorstieg'),
  nachstieg('Nachstieg'),
  rotpunkt('Rotpunkt'),
  alleingang('Alleingang');

  const TourStyle(this.databaseValue);

  final String databaseValue;

  static TourStyle fromDatabase(String value) {
    return TourStyle.values.firstWhere(
      (style) => style.databaseValue == value,
      orElse: () => throw FormatException('Unknown tour style: $value'),
    );
  }
}

class Tour {
  Tour({
    required this.id,
    required this.routeId,
    required DateTime date,
    required this.style,
    required this.notes,
    this.photoPath,
  }) : date = DateTime(date.year, date.month, date.day);

  final int id;
  final int routeId;
  final DateTime date;
  final TourStyle style;
  final String notes;
  final String? photoPath;
}
