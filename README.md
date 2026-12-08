# LingGaling

**Ilocano symptom terms → standardized medical terms.** A deterministic, on-device translator built on a Moore DFA and a pushdown automaton.

Flutter · Dart 3 · SQLite · no network calls · no machine learning

<p align="center">
  <img src="docs/assets/screen_start.jpg" width="220" alt="Start screen">
  &nbsp;
  <img src="docs/assets/screen_translated.jpg" width="220" alt="Translated result">
  &nbsp;
  <img src="docs/assets/screen_how_technical.jpg" width="220" alt="Automaton trace">
</p>

## Demo

| Build | How to run |
| --- | --- |
| **Web** (fastest) | Unzip `LingGaling-Web.zip`, double-click `Start LingGaling.bat`, or serve it yourself: `py -m http.server 8080 --directory web` then open `http://localhost:8080/`. |
| **Android** | Install `dist/LingGaling.apk` (allow installs from the file manager; it is debug-signed). |
| **Windows CLI** | `dist/LingGaling.exe "awan ti gurigor, ngem nakaro a sakit ti ulok"` |
| **From source** | `cd app && flutter run` · engine tests: `cd engine && dart test` |

### Suggested demo flow

1. **Start** → the launch motion (leaf draws, pulse draws, name fades, Start rises).
2. Type `Awan ti gurigor, ngem nakaro a sakit ti ulok` → **fever (negated, exact)** and **cephalalgia (severe, synonym)**. The pulse sweeps the result as it lands.
3. Type `napudot ti ulo` → **ERROR: BLOCKED_IDIOM** (the hot-tempered idiom).
4. Type `panagsakit ti ulo` → **NOT RECOGNIZED**, but it still shows `Recognized: ulo (head)` and `Ignored: panagsakit`.
5. Open **How it works** → step through the PDA trace; switch Plain/Technical.
6. Open **Settings → Automaton view → Train station**, then run the first phrase again and open How it works → the metro-map trace with the stack branch line.
7. Open the **menu → Automata** → the whole automaton as a pan/zoom map.

## What it does

- Takes typed Ilocano terms and short descriptions about fever-related illness.
- Recognizes words with a **Moore DFA**, checks phrase structure with a **PDA** (the stack keeps negation and severity attached to the right symptom and resets at clause boundaries), and resolves clauses through a **combination table**.
- Shows the medical term with its **mapping type** (exact / synonym / broader), **negation** and **severity**.
- Never guesses: unknown words are skipped and listed, and invalid structures return `NOT RECOGNIZED` or `ERROR` with a reason code (`UNKNOWN_WORD`, `INVALID_STRUCTURE`, `NO_COMBINATION`, `BLOCKED_IDIOM`, `TERM_PENDING`).
- Saves recent inputs (reuse or clear), offers copy-as-text, a dark/light theme, text size and reduce-motion settings.
- Automaton tracking: a step-by-step PDA trace, plus the train-station map view.

## How the automaton works

```
raw input -> Normalizer -> Tokenizer -> Moore DFA -> PDA -> Resolver -> TranslationResult
                                          |            |          |
                                       UNKNOWN_WORD  INVALID_   NO_COMBINATION
                                                     STRUCTURE   BLOCKED_IDIOM
                                                                 TERM_PENDING
```

- **Moore DFA** (`engine/lib/models/moore_dfa.dart`): every state shares the same transitions, so it is a dictionary lookup from a normalized word to `(state, class, term)`; unknown words reach `q⊥`.
- **PDA** (`engine/lib/models/pda.dart`): READ/CLOSE/ACCEPT states with rules R1-R9 (push modifier/predicate, skip function words, compose predicate + body, record symptom, attach modifiers, clause boundaries, accept with an empty stack).
- **Resolver** (`engine/lib/models/resolver.dart`): clause key `predicate+body` (e.g. `qPAIN+qHEAD`) or a symptom concept (e.g. `qFEVER`).

**Word bank** (`db/`, the single source of truth): 29 concepts, 111 surface forms, 22 combination rows. Terms the group has not confirmed are stored as `NULL` and resolve to `TERM_PENDING` instead of an invented term. 40 evaluation cases run in `engine/test/evaluation_test.dart`.

## Repository layout

```
db/            schema + seed data (single source of truth)
engine/        pure Dart package: Normalizer, DFA, PDA, Resolver, pipeline, evaluation
app/           Flutter app (Android, iOS, web) + CLI seed data
evaluation/    test_cases.csv and results/
docs/          design bible, automata + lexicon, Group 5 paper (PDF + HTML)
tool/          seed/doc/icon generators
dist/          APK, web bundle and CLI executable
```

## Documentation

- [`docs/LingGaling-App-Design-Bible.pdf`](docs/LingGaling-App-Design-Bible.pdf) - concept, functions, automata, tech stack, UI/UX, screenshots.
- [`docs/LingGaling-Automata-and-Lexicon.pdf`](docs/LingGaling-Automata-and-Lexicon.pdf) - the full automata diagram and the annotated word list.
- [`docs/LingGaling-Group5-Project-Documentation.pdf`](docs/LingGaling-Group5-Project-Documentation.pdf) - the group paper (architecture, pseudocode, code documentation, calendar, contribution matrix).
- [`BUILD_LOG.md`](BUILD_LOG.md) - every decision taken where the design guide was open (`[O]`), in order.

## Design

Follows the LingGaling Design Bible: dark and light palettes (dark follows the system), Inter for the interface, Source Serif 4 for the Ilocano input and result terms, monospace for the trace, pill chips and segmented controls, 24 dp cards and 28 dp input. The leaf-and-pulse mark is drawn in code; app icons are generated by `tool/generate_brand_assets.ps1`.

## Tests

```
cd engine && dart test     # 18 tests: normalizer, DFA, PDA, evaluation
cd app && flutter test     # 14 widget tests: result states, history, copy, train map, settings
```

## Notes

Feasibility prototype for COSC 302 (Automata and Language Theory), BSCS 3-5, PUP Sta. Mesa. **For decision support only - not a diagnosis, not a clinical tool.** Several terms and mapping types are still open decisions for the group and are documented in `BUILD_LOG.md`.
