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
| **Linux CLI** | `tool/build_cli_linux.sh install` then `LingGaling "awan ti gurigor, ngem nakaro a sakit ti ulok"` ([Linux](#linux)) |
| **Linux desktop** | `cd app && flutter run -d linux` ([Linux](#linux)) |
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
app/           Flutter app (Android, iOS, Linux, web) + CLI seed data
evaluation/    test_cases.csv and results/
docs/          design bible, automata + lexicon, Group 5 paper (PDF + HTML)
tool/          seed/doc/icon generators, Linux CLI build script
scripts/       setup checker (prerequisites, pub get, tests)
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

## Linux

Everything below runs fully offline on Linux: the CLI, the desktop app and the web build.

### Prerequisites

- **git** and the **Dart SDK >= 3.0** (or Flutter, which bundles Dart) — <https://docs.flutter.dev/get-started/install>
- For the **desktop app**, the Flutter Linux toolchain (per the [flutter.dev Linux setup docs](https://docs.flutter.dev/platform-integration/linux/setup)):

  Fedora:

  ```console
  $ sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel gcc-c++ sqlite-libs python3
  ```

  Ubuntu / Debian:

  ```console
  $ sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev libstdc++-12-dev libsqlite3-0 python3
  ```

To check everything at once, run the setup script. It never installs anything: it prints the commands above for whatever is missing, then runs `dart pub get` / `flutter pub get` and both test suites. Use `./scripts/setup.sh --check` for the report only.

```console
$ ./scripts/setup.sh
```

### CLI

```console
$ tool/build_cli_linux.sh              # builds dist/LingGaling
$ tool/build_cli_linux.sh install      # builds, then installs to ~/.local/bin
$ LingGaling "awan ti gurigor, ngem nakaro a sakit ti ulok"
$ tool/build_cli_linux.sh uninstall    # removes ~/.local/bin/LingGaling
```

The binary is self-contained: the word bank is compiled in (`engine/bin/seed_data.g.dart`, generated from `db/*.sql`), so it runs from any directory and needs no Dart/Flutter SDK at runtime. With no arguments it starts the interactive prompt, like the Windows CLI. Output format and exit codes are identical to `dist/LingGaling.exe`.

### Desktop app

```console
$ cd app && flutter run -d linux       # debug run
$ cd app && flutter build linux        # release bundle
```

The release bundle lands in `app/build/linux/x64/release/bundle/` (run `linggaling_app` from there). SQLite works on Linux through `sqflite_common_ffi`, backed by the system `libsqlite3` (already present on most distros; `sudo dnf install sqlite-libs` / `sudo apt install libsqlite3-0` otherwise). The database is created at `$XDG_DATA_HOME/linggaling/` (usually `~/.local/share/linggaling/`).

### Web

```console
$ cd app && flutter build web
$ ./start-web.sh                       # serves http://localhost:8080 (python3)
```

`start-web.sh` is the Linux counterpart of the Windows `Start LingGaling.bat`: it serves `app/build/web` (or an extracted `LingGaling-Web.zip`) on `127.0.0.1`, port 8080 by default — `./start-web.sh <directory> <port>` to override.

## Notes

Feasibility prototype for COSC 302 (Automata and Language Theory), BSCS 3-5, PUP Sta. Mesa. **For decision support only - not a diagnosis, not a clinical tool.** Several terms and mapping types are still open decisions for the group and are documented in `BUILD_LOG.md`.
