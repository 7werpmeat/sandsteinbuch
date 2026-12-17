import 'package:flutter_test/flutter_test.dart';
import 'package:gipfelbuch/features/routes/domain/saxon_grade.dart';

void main() {
  const scale = [
    'I', 'II', 'III', 'IV', 'V', 'VI', //
    'VIIa', 'VIIb', 'VIIc', 'VIIIa', 'VIIIb', 'VIIIc',
    'IXa', 'IXb', 'IXc', 'Xa', 'Xb', 'Xc',
    'XIa', 'XIb', 'XIc', 'XIIa', 'XIIb', 'XIIc',
  ];

  test('parses every grade of the scale and keeps its label', () {
    for (final label in scale) {
      expect(SaxonGrade.parse(label).label, label);
    }
    expect(SaxonGrade.all, hasLength(24));
  });

  test('sorts all grades by scale, not alphabetically', () {
    final shuffled = [...scale.reversed, ...scale]..shuffle();
    final sorted = shuffled.map(SaxonGrade.parse).toList()..sort();
    expect(sorted.map((g) => g.label).toSet().toList(), scale);
    // Alphabetical order would put 'IV' before 'V' and 'IXa' before 'V'.
    expect(SaxonGrade.parse('V') < SaxonGrade.parse('IXa'), isTrue);
    expect(SaxonGrade.parse('VI') < SaxonGrade.parse('VIIa'), isTrue);
    expect(SaxonGrade.parse('VIIb') < SaxonGrade.parse('VIIIa'), isTrue);
    expect(SaxonGrade.parse('XIIc') > SaxonGrade.parse('XIIa'), isTrue);
  });

  test('each grade is strictly harder than the previous one', () {
    for (var i = 1; i < scale.length; i++) {
      expect(
        SaxonGrade.parse(scale[i - 1]).compareTo(SaxonGrade.parse(scale[i])),
        lessThan(0),
        reason: '${scale[i - 1]} < ${scale[i]}',
      );
    }
  });

  test('tolerates whitespace and case', () {
    expect(SaxonGrade.tryParse(' viia '), SaxonGrade.parse('VIIa'));
    expect(SaxonGrade.tryParse('IXB'), SaxonGrade.parse('IXb'));
  });

  test('invalid grades return null and never throw from tryParse', () {
    for (final input in [
      null,
      '',
      ' ',
      'VII',
      'VIId',
      'XIII',
      'IIa',
      '7a',
      'abc',
      'VIIa+',
    ]) {
      expect(SaxonGrade.tryParse(input), isNull, reason: '$input');
    }
    expect(() => SaxonGrade.parse('VII'), throwsFormatException);
  });

  test('compareText sorts invalid grades after valid ones', () {
    final texts = ['kaputt', 'VIIa', 'III', '', 'XIIc'];
    texts.sort(SaxonGrade.compareText);
    expect(texts, ['III', 'VIIa', 'XIIc', '', 'kaputt']);
  });
}
