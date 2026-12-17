/// A grade on the Saxon climbing scale (I to XIIc).
///
/// Ordering follows the scale, never the text: `VI < VIIa < VIIb < VIIIa`.
class SaxonGrade implements Comparable<SaxonGrade> {
  const SaxonGrade._(this.rank);

  /// All grades from easiest to hardest.
  static const List<String> labels = [
    'I', 'II', 'III', 'IV', 'V', 'VI', //
    'VIIa', 'VIIb', 'VIIc', 'VIIIa', 'VIIIb', 'VIIIc',
    'IXa', 'IXb', 'IXc', 'Xa', 'Xb', 'Xc',
    'XIa', 'XIb', 'XIc', 'XIIa', 'XIIb', 'XIIc',
  ];

  static final List<SaxonGrade> all = [
    for (var i = 0; i < labels.length; i++) SaxonGrade._(i),
  ];

  /// Position on the scale, 0 for `I`.
  final int rank;

  String get label => labels[rank];

  /// Returns `null` for unknown or malformed input instead of throwing.
  /// Surrounding whitespace is ignored; the roman part is case-insensitive,
  /// the letter suffix must be a, b or c.
  static SaxonGrade? tryParse(String? input) {
    final text = input?.trim() ?? '';
    final match = RegExp(r'^([IVXivx]+)([abcABC]?)$').firstMatch(text);
    if (match == null) return null;
    final normalized =
        match.group(1)!.toUpperCase() + match.group(2)!.toLowerCase();
    final index = labels.indexOf(normalized);
    return index < 0 ? null : all[index];
  }

  /// Like [tryParse] but throws [FormatException] for invalid input.
  static SaxonGrade parse(String input) =>
      tryParse(input) ?? (throw FormatException('Unknown Saxon grade', input));

  /// Compares raw grade texts; invalid grades sort after all valid ones.
  static int compareText(String a, String b) {
    final ga = tryParse(a);
    final gb = tryParse(b);
    if (ga == null && gb == null) return a.compareTo(b);
    if (ga == null) return 1;
    if (gb == null) return -1;
    return ga.compareTo(gb);
  }

  bool operator <(SaxonGrade other) => rank < other.rank;
  bool operator >(SaxonGrade other) => rank > other.rank;
  bool operator <=(SaxonGrade other) => rank <= other.rank;
  bool operator >=(SaxonGrade other) => rank >= other.rank;

  @override
  int compareTo(SaxonGrade other) => rank.compareTo(other.rank);

  @override
  bool operator ==(Object other) => other is SaxonGrade && other.rank == rank;

  @override
  int get hashCode => rank.hashCode;

  @override
  String toString() => label;
}
