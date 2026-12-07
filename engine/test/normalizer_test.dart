import 'package:linggaling_engine/linggaling_engine.dart';
import 'package:test/test.dart';

import 'support/seed_loader.dart';

void main() {
  late Lexicon lexicon;

  setUpAll(() {
    lexicon = loadSeedLexicon();
  });

  test('lowercases, strips punctuation and collapses spaces', () {
    final words = const Normalizer().normalize('  Gurigor,  NAKARO. ', lexicon);
    expect(words, <String>['gurigor', 'nakaro']);
  });

  test('merges multi-word lexicon entries by longest match', () {
    expect(
      const Normalizer().normalize('awan pay ti gurigor', lexicon),
      <String>['awan pay', 'ti', 'gurigor'],
    );
    expect(
      const Normalizer().normalize('nupay kasta', lexicon),
      <String>['nupay kasta'],
    );
  });

  test('moves unay in front of the word it follows', () {
    expect(
      const Normalizer().normalize('napudot unay', lexicon),
      <String>['unay', 'napudot'],
    );
  });

  test('replaces a slash with ken (documented [O] default)', () {
    expect(
      const Normalizer().normalize('gurigor/panaglamiis', lexicon),
      <String>['gurigor', 'ken', 'panaglamiis'],
    );
  });

  test('returns no words for punctuation-only input', () {
    expect(const Normalizer().normalize(' ., ', lexicon), isEmpty);
  });
}
