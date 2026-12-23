import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/core/localization/strings.dart';

void main() {
  test('Bangla and English string tables have identical keys', () {
    final bn = S.bn.keys.toSet(), en = S.en.keys.toSet();
    expect(bn.difference(en), isEmpty, reason: 'missing in en');
    expect(en.difference(bn), isEmpty, reason: 'missing in bn');
  });

  test('placeholders match between languages', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final k in S.en.keys) {
      final a = ph.allMatches(S.en[k]!).map((m) => m[1]).toSet();
      final b = ph.allMatches(S.bn[k]!).map((m) => m[1]).toSet();
      expect(b, a, reason: 'placeholder mismatch for $k');
    }
  });

  test('Bangla digits and durations', () {
    final s = S(true);
    expect(s.localizeDigits('2025'), '২০২৫');
    expect(s.duration(45), '৪৫ সেকেন্ড');
    expect(s.duration(90), '১ মিনিট ৩০ সেকেন্ড');
    expect(S(false).duration(120), '2 min');
  });
}
