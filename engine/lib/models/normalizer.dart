import 'entities.dart';

/// Normalizer and Tokenizer (design guide section 7).
///
/// [Normalizer.normalize] returns the words ready for the Moore DFA.
/// Multi-word lexicon entries are merged into a single element that still
/// contains a space, so the DFA can look them up as one word.
class Normalizer {
  const Normalizer();

  List<String> normalize(String raw, Lexicon lexicon) {
    // 1. Lowercase.
    var text = raw.toLowerCase();

    // 2. Remove punctuation such as commas and periods.
    text = text.replaceAll(RegExp(r'[.,!?;:"()\[\]{}]'), ' ');

    // 3. Slash handling [O]. Default used here: '/' becomes 'ken'.
    // TODO(slash): the group has not decided the slash rule (section 14).
    text = text.replaceAll('/', ' ken ');

    // 4. Trim and collapse spaces.
    text = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) return const <String>[];

    // 5. Merge multi-word entries by longest match.
    final words =
        _mergeMultiWordEntries(const Tokenizer().tokenize(text), lexicon);

    // 6. 'unay' comes after the word it modifies, but the PDA wants
    //    modifiers first: move it in front of that word.
    _moveUnay(words);

    // 7. Spelling variants are separate lexicon rows; no affix rules in v1 [O].
    return words;
  }

  List<String> _mergeMultiWordEntries(List<String> words, Lexicon lexicon) {
    final forms = <String>{};
    var maxLength = 1;
    for (final form in lexicon.conceptByForm.keys) {
      if (!form.contains(' ')) continue;
      forms.add(form);
      final length = form.split(' ').length;
      if (length > maxLength) maxLength = length;
    }
    if (forms.isEmpty) return words;

    final merged = <String>[];
    var i = 0;
    while (i < words.length) {
      String? match;
      for (var length = maxLength; length >= 2; length--) {
        if (i + length > words.length) continue;
        final candidate = words.sublist(i, i + length).join(' ');
        if (forms.contains(candidate)) {
          match = candidate;
          break;
        }
      }
      if (match == null) {
        merged.add(words[i]);
        i += 1;
      } else {
        merged.add(match);
        i += match.split(' ').length;
      }
    }
    return merged;
  }

  void _moveUnay(List<String> words) {
    for (var i = 1; i < words.length; i++) {
      if (words[i] == 'unay') {
        final previous = words[i - 1];
        words[i - 1] = words[i];
        words[i] = previous;
      }
    }
  }
}

/// Splits normalized text on spaces.
class Tokenizer {
  const Tokenizer();

  List<String> tokenize(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const <String>[];
    return trimmed.split(RegExp(r'\s+'));
  }
}
