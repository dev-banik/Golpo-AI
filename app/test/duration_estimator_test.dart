import 'package:flutter_test/flutter_test.dart';
import 'package:golpo_ai/domain/duration_estimator.dart';

void main() {
  test('counts Bangla words, ignoring lone punctuation', () {
    expect(DurationEstimator.countWords('আজকে একটা সুন্দর গ্রামের গল্প বানাও।'), 6);
    expect(DurationEstimator.countWords('রহিম চাচা বললেন , "চলো যাই" ।'), 5);
    expect(DurationEstimator.countWords('   '), 0);
  });

  test('counts English words', () {
    expect(DurationEstimator.countWords('Once upon a time, in a small village.'), 8);
  });

  test('Bangla speech is slower than English for same word count', () {
    const text = 'one two three four five six seven eight nine ten';
    expect(DurationEstimator.speechSeconds(text, 'bn'), greaterThan(DurationEstimator.speechSeconds(text, 'en')));
  });

  test('planned scene counts scale with duration', () {
    expect(DurationEstimator.plannedSceneCount(10), 2);
    expect(DurationEstimator.plannedSceneCount(60), 9);
    expect(DurationEstimator.plannedSceneCount(600), 50);
  });

  test('target words grow with duration and language pace', () {
    final w10 = DurationEstimator.targetWords(10, 'bn');
    final w600 = DurationEstimator.targetWords(600, 'bn');
    expect(w600, greaterThan(w10 * 40));
    expect(DurationEstimator.targetWords(60, 'en'), greaterThan(DurationEstimator.targetWords(60, 'bn')));
  });

  test('estimate flags short and long scripts', () {
    final shortEst = DurationEstimator.estimate(['এক দুই তিন'], 'bn', 60);
    expect(shortEst.tooShort, isTrue);
    final words = List.filled(105, 'শব্দ').join(' ');
    final ok = DurationEstimator.estimate([words], 'bn', 60);
    expect(ok.tooShort, isFalse);
    expect(ok.tooLong, isFalse);
    expect(ok.sceneCount, 1);
    final long = DurationEstimator.estimate([List.filled(400, 'word').join(' ')], 'en', 60);
    expect(long.tooLong, isTrue);
  });

  test('faster TTS rate shortens estimate', () {
    const t = 'আমি তোমাকে একটা গল্প বলি শোনো';
    expect(
      DurationEstimator.speechSeconds(t, 'bn', ttsRate: 0.7),
      lessThan(DurationEstimator.speechSeconds(t, 'bn', ttsRate: 0.4)),
    );
  });
}
