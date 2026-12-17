import 'saxon_grade.dart';

enum RouteSort { name, grade }

class RouteSearchQuery {
  const RouteSearchQuery({
    this.text = '',
    this.area,
    this.minGrade,
    this.maxGrade,
    this.sort = RouteSort.name,
  });

  /// Matched case-insensitively against route name and summit.
  final String text;

  /// `null` means all areas.
  final String? area;

  /// Inclusive bounds; routes with an unparsable grade never match a bound.
  final SaxonGrade? minGrade;
  final SaxonGrade? maxGrade;

  final RouteSort sort;

  RouteSearchQuery copyWith({
    String? text,
    String? Function()? area,
    SaxonGrade? Function()? minGrade,
    SaxonGrade? Function()? maxGrade,
    RouteSort? sort,
  }) {
    return RouteSearchQuery(
      text: text ?? this.text,
      area: area != null ? area() : this.area,
      minGrade: minGrade != null ? minGrade() : this.minGrade,
      maxGrade: maxGrade != null ? maxGrade() : this.maxGrade,
      sort: sort ?? this.sort,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RouteSearchQuery &&
      other.text == text &&
      other.area == area &&
      other.minGrade == minGrade &&
      other.maxGrade == maxGrade &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(text, area, minGrade, maxGrade, sort);
}
