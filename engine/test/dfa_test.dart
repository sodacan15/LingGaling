import 'package:linggaling_engine/linggaling_engine.dart';
import 'package:test/test.dart';

import 'support/seed_loader.dart';

void main() {
  late Lexicon lexicon;

  setUpAll(() {
    lexicon = loadSeedLexicon();
  });

  test('maps known words to (class, term) tokens', () {
    final (tokens, skippedWords) =
        MooreDfa(lexicon).run(<String>['sakit', 'ti', 'ulok']);
    expect(skippedWords, isEmpty);
    expect(
      tokens.map((token) => '${token.conceptId}:${token.tokenClass}'),
      <String>['qPAIN:p', 'qFUNC:f', 'qHEAD:b'],
    );
  });

  test('skips unknown words and keeps the known ones', () {
    final (tokens, skippedWords) =
        MooreDfa(lexicon).run(<String>['gurigor', 'nangato', 'ubing', 'uyek']);
    expect(skippedWords, <String>['nangato', 'ubing']);
    expect(tokens, hasLength(2));
    expect(
      tokens.map((token) => token.conceptId),
      <String>['qFEVER', 'qCOUGH'],
    );
  });

  test('function words are never unknown', () {
    final (tokens, skippedWords) = MooreDfa(lexicon)
        .run(<String>['ti', 'a', 'nga', 'iti', 'ni', 'dagiti', 'diay']);
    expect(skippedWords, isEmpty);
    expect(tokens, hasLength(7));
    expect(tokens.every((token) => token.conceptId == 'qFUNC'), isTrue);
  });
}
