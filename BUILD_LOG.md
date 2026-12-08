# LingGaling build log

- Date: 2026-12-07
- Agent: OpenCode (SubQ Savant 1.4 Free)
- Source: `LingGaling App Design Guide`, draft v0.1 (Dec 7, 2026), COSC 302
- Target folder: `C:\Users\admin\Desktop\LingGaling`

This file records what I built, the decisions I took where the guide is
silent or marked `[O]`, and what I could not verify here.

## Environment

- `dart` and `flutter` were not installed on this machine.
- To verify the code I downloaded **Dart SDK 3.14.2** and **Flutter 3.50.2**
  into `%TEMP%\opencode` (no system install, nothing outside the project was
  changed).
- There is no Android SDK, Xcode or device here, so the app was not built or
  run on Android/iOS.

## Build order (section 13)

- [x] M0 - repo scaffold: `db/`, `engine/` (pure Dart), `app/` (Flutter), docs
- [x] M1 - SQL seed files, entities, repository interface, SQLite repository
- [x] M2 - normalizer + Moore DFA
- [x] M3 - PDA
- [x] M4 - resolver + pipeline + controller
- [x] M5 - screen + main (written and widget-tested; not run on a device)
- [x] M6 - evaluation runner + tests

## Verification

| Check | Result |
| --- | --- |
| `dart analyze` in `engine/` | No issues found |
| `dart test` in `engine/` | 17 tests passed (5 normalizer, 3 DFA, 8 PDA, 1 evaluation) |
| Seed evaluation cases | `C01`-`C12` behave as recorded in `evaluation/test_cases.csv`; `C12` is not asserted because the slash rule is `[O]` |
| SQL files in SQLite (via Python 3.14 `sqlite3`) | Schema builds; 17 concept rows, 70 lexicon entries, 10 combination rows; the multi-word forms are `awan pay`, `bassit laeng`, `nupay kasta` |
| `flutter analyze` in `app/` | No errors/warnings. 4 info-level notices that `package:flutter/material.dart` is deprecated in Flutter 3.50.2 in favor of `material_ui`; that package is not a dependency and the guide asks for built-in Flutter, so the standard import stays |
| `flutter test` in `app/` | 3 widget tests passed (accepted result, unknown word, term pending) |
| `dart compile exe` + smoke test | `LingGaling.exe` (6.4 MB, self-contained) on the Desktop: case 1 gives two clauses, `napudot ti ulo` gives `BLOCKED_IDIOM`, `panagsakit ti ulo` names `panagsakit`, and interactive mode works |
| `flutter build web --release` | Built and served from `C:\Users\admin\Desktop\LingGaling Web\`; driven in a real Chromium browser: `Awan ti gurigor, ngem nakaro a sakit ti ulok` shows `fever` (negated) and `cephalalgia` (severe), `napudot ti ulo` shows `ERROR BLOCKED_IDIOM` |

Not verified: running on an Android/iOS device or emulator (M5's "done when"),
iOS/Android builds, and the runtime SQLite path in the app (sqflite needs a
device; the SQL itself was validated). No GitHub remote was created - the
guide lists GitHub `[V]` but there are no credentials here and the user did
not ask for one.

## Decisions taken where the guide is open

| Topic | Tag | What I did |
| --- | --- | --- |
| Slash handling | [O] | Default from section 7: `/` -> `ken`. TODO in `normalizer.dart`. |
| Unknown words | [O] | Reject the whole input (default). No skip-and-log. |
| Affix rules | [O] | None; spelling variants are separate lexicon rows. |
| `ngamin` class | [O] | `x` (default); it behaves like `but` in the PDA. |
| `qCONJ` state | [O] | Added as a concept state with class `x`. |
| Multiple severity modifiers | [O] | `severe` wins over `mild`; TODO in `resolver.dart`. |
| Evaluation label for NULL mapping | [O] | `pending`; the guide only allows exact/synonym/broader/not recognized, so this is a TODO. |
| Seed data in engine tests | [O] | Read `db/*.sql` directly with a tiny INSERT parser; no second copy. |
| Bundling SQL as assets | [O] | Generated copies in `app/assets/db/`, synced by `tool/sync_db_assets.dart`. |
| Database rebuild | [D] | Version is part of the SQLite file name (`linggaling_v1.db`); bump it when the SQL changes. |
| Platform runners | [O] | Generated `android/` and `ios/` with Flutter 3.50.2 defaults. They are not in the guide's tree, but the app needs them to launch. |
| App name / package id / min OS | [O] | Display name `LingGaling`; Android id `com.linggaling.linggaling_app`, iOS id `com.linggaling.linggalingApp`; Flutter's default minimum versions. |
| Standalone exe | - | Added `engine/bin/linggaling.dart` plus a generator that embeds `db/*.sql` into `bin/seed_data.g.dart`; compiled with `dart compile exe`. A GUI build would need Visual Studio (Flutter Windows) or the Android SDK, and neither is installed. |
| Web target | - | Requested by the user; the guide targets Android and iOS only. On web the SQLite path is unavailable, so `main.dart` uses `buildSeedLexicon()` (generated from `db/*.sql`) instead. The mobile path still uses SQLite. |
| Case 2 / case 3 expected result | - | Section 12 says "ACCEPTED: pain + abdomen (term pending)", but 10.1 says a NULL term is `ERROR, TERM_PENDING`. I followed 10.1 and flagged the conflict in the README. |
| Case 11 / case 12 | [O] | Rejection is recorded for both; case 12 is not asserted in the evaluation test. |

## Left as TODO in code

Search for `TODO(` in `engine/` and `app/`: slash rule, multiple severity,
mapping label, database rebuild, theme. No lexicon entries, medical terms or
mappings were invented: unconfirmed values are `NULL` in the SQL.

## Update (same day): lexicon expansion from the annotated working document

Input: `Annotated_Mac.pdf` (LingGaling Development Annotations v1, Nov 29
2026) plus a few live web cross-checks of the new terms.

### Added
- Existing concepts: `ulomo` (qHEAD), `nadagsen` (qSEV), `nalaka` (qMILD),
  `nagliamis` (qCHILL).
- 11 new concept states from the verifier glosses in section 4.3: qVOMIT,
  qDIARRHEA, qWEAKNESS, qFATIGUE, qBLEEDGUMS, qNOSEBLEED, qJOINT, qMUSCLE,
  qDRYCOUGH, qJAUNDICE, qREDEYE.
- 14 new surface forms (several multi-word) and 11 new combination rows,
  e.g. `sakit ti masel` -> myalgia, `sakit ti susuop` -> arthralgia.
- Data is now **28 concepts, 88 surface forms, 21 combinations**.

### Kept out (rejected or unconfirmed by the verifiers)
`ubbo` (uyek only), `sipug`/`angid`, `nalalo`, `wenno` (OR, not AND),
`kamoras`/`kamuras`, `trangkaso`, `tuko`/`sarut`/`angkit`, `nangato`.
The reasons are recorded as comments in `db/seed_lexicon.sql`.

### Decisions
- New symptom terms are the verifiers' English glosses; `mapping_type`
  stays `NULL` [O].
- Where the annotated cells conflict (`panateng` vs `sipug`/`angid`),
  I followed Verifier 2's explicit "Don't include".
- `masel` stays beside `piskel` because source C2 uses it, although the web
  check shows `masel` is the borrowed/Tagalog form and `piskel` the Ilocano one.
- `panagliamis` (spelling used in C2) is not added, only `nagliamis`; C12 stays
  NOT RECOGNIZED.
- Fixed a real bug found while expanding: the SQL statement splitter (app and
  test loader) now ignores `;` inside string literals.

### Verification of the expansion

| Check | Result |
| --- | --- |
| SQL in SQLite | 28 concept rows, 88 lexicon entries, 21 combinations, no duplicate surface forms |
| `dart test` in `engine/` | 17 tests pass; evaluation cases C01-C11 and C13-C20 pass (C12 still `[O]`) |
| `flutter test` in `app/` | 3 widget tests pass |
| `LingGaling.exe` | Rebuilt; `panagsarwa ken panagtakki` -> vomiting/diarrhea, `sakit ti masel` -> myalgia |
| Web build | Rebuilt and driven in Chromium: `panagsarwa ken panagtakki` -> vomiting/diarrhea |

## Update 2: linked synonyms + skip unknown words

Requested by the user: link synonyms, and when a sentence contains some
recognizable words, ignore the rest and show the words that have meaning.

### Behavior change
- `MooreDfa.run` now returns `(tokens, skippedWords)` and no longer rejects on
  an unknown word. This settles the guide's open decision (section 14:
  reject or skip and log) on the **skip** side.
- `TranslationResult` gained `recognizedTokens` and `ignoredWords`.
- The screen and the CLI now show `Ignored: ...`, and when the structure
  fails they also list `word (term)` for each recognized content word.
- If nothing at all is recognized, the result stays `NOT RECOGNIZED,
  UNKNOWN_WORD` with the first unknown word.

### Synonyms linked
- qPAIN: `masakit`
- qNEG: `saanen`, `dida`, `dikayo`
- qCHILL: `panagliamis` (the spelling used in source C2)
- qCOLD / qCHILL / qRASH combination terms filled with `runny nose`,
  `chills`, `rash` (the annotated document confirms the glosses; they were
  `NULL` before).
- 93 surface forms now.

### Tests
- New DFA test for skipping unknown words.
- App widget tests are now 5: accepted, skip + `Ignored`, term pending,
  recognized-words fallback, fully unknown input.
- Evaluation: C08, C09 and C12 changed from rejected to accepted; C21
  (`sakit daytoy ulok`) added. C12 is still not asserted (slash rule `[O]`).
- `dart test` engine: 17 pass. `flutter test` app: 5 pass.
- `LingGaling.exe` and the web build rebuilt and checked:
  `Aggurigor diay ubing` -> fever + `Ignored: ubing`;
  `panagsakit ti ulo` -> `INVALID_STRUCTURE` + `Recognized: ulo (head)` +
  `Ignored: panagsakit`.

## Update 3: mapping_type labels

The user confirmed the second reading of "link synonyms": assign the
`exact` / `synonym` / `broader` labels on the combination rows.

- **exact** (10): fever, cough, chills, rash, vomiting, diarrhea, bleeding
  gums, nose bleeding, dry cough, jaundice.
- **synonym** (7): runny nose (`panateng` = colds), cephalalgia (headache),
  fever for `napudot` + body, weakness (weakening), eye redness (redness of
  eyes), arthralgia (joint pain), myalgia (muscle pain).
- **broader** (1): fatigue for "easy fatigability".
- **NULL**: qPAIN + qABD and qPAIN + qBODY (no confirmed term yet), and the
  blocked qHOT + qHEAD idiom.

These labels are defaults for the group to review `[O]`; no claim about a
standardized vocabulary is intended.

Verification: `dart test` 17 pass, `flutter test` 5 pass, `LingGaling.exe` and
the web build rebuilt. The results CSV now records labels such as
`exact;synonym`, and the web UI shows `mapping: exact` / `mapping: synonym`.

## Update 4: possessive forms of uyek

The user tested `nakaro ti uyekko`; it failed because `uyekko` was not in the
lexicon (only `uyek`, `aguyek`, `panagguyek` were).

- Added `uyekko`, `uyekmo`, `uyekna`, `uyekda` to qCOUGH, following the same
  possessive-enclitic pattern already seeded for `ulo`, `buksit`, `bagi`,
  `tian` and `gurigor`.
- TODO `[O]`: these are analogical forms, not yet in the verifier table.
- Added evaluation case C22 (`nakaro ti uyekko` -> cough, severe).
- 97 surface forms now. `dart test` 17 pass, `flutter test` 5 pass, and
  `LingGaling.exe` now gives
  `ACCEPTED: cough (mapping: exact, severity: severe) [qCOUGH]`.

## Update 5: design bible UI, fonts, icons and the trace view

The user supplied the LingGaling Design Bible (draft) and the logo, and asked
for the mobile app and the desktop web app. The design is implemented in the
shared Flutter codebase.

### Design system
- Colors: the dark and light palettes from the bible; follows the system theme.
- Type: Inter 400/500/600 and Source Serif 4 400/600, downloaded from Google
  Fonts and bundled under `app/assets/fonts/` (OFL).
- Shapes: pill chips and segmented controls, 24 dp cards, 28 dp input.
- Components: gradient header with the logo, input card, Translate pill,
  Result / How it works and Plain / Technical switches, status cards, chips,
  and the "For decision support only" footer.

### Screens
- **Result**: Translated / Not recognized / Error with status icons, serif
  terms, Negated / Severe / Mild and Exact / Synonym / Broader / Mapping
  pending chips, clause keys, plus recognized and ignored words.
- **How it works**: stage cards 1 Normalizer, 2 Words (DFA), 3 Structure
  (PDA), 4 Lookup (Resolver). The PDA card has play/pause, prev/next and
  Plain/Technical descriptions.
- Engine support: `PdaTraceStep` and an optional trace parameter on
  `Pda.parse`; `TranslationTrace` and `translateWithTrace` in the pipeline.

### Logo and icons
- The supplied logo arrived as an inline image, not a file, so I redrew the
  leaf-and-pulse mark with the bible's teal/lilac gradient in
  `tool/generate_brand_assets.ps1` and generated all Android mipmaps, all 15
  iOS AppIcon sizes, the web icons/favicon, and `app/assets/brand/logo.png`
  for the in-app header.
- Android and iOS display names are `LingGaling`.

### Verification
- `dart analyze` engine: no issues; `dart test`: 18 tests.
- `flutter analyze` app: only the known `material.dart` info notices;
  `flutter test`: 6 widget tests (including the dark theme).
- Web build served in Chromium: the Result tab shows fever/Negated/Exact and
  cephalalgia/Severe/Synonym; How it works shows the 12-step trace with stack
  details (e.g. R5, q0 to q1, `mn top` / `Z0`).
- `LingGaling.exe` was rebuilt with the traced engine.

### Notes
- The visual design is implemented from the bible's palette, type and
  component descriptions; further visual polish is the author's to refine.
- `package:flutter/material.dart` is still the standard import; the SDK's
  suggested replacement is not a dependency.

## Update 6: further vocabulary expansion

The user asked to expand the words and synonyms before packaging the mobile
app.

### Added
- New concept **qDYSPNEA** (s, difficulty breathing) with `narigat a
  panaganges`, `nairut a panaganges`, `marigatan nga aganges` (annotated doc
  4.2 verifier glosses) and its combination row (`difficulty breathing`,
  exact).
- Cross-checked synonyms:
  - qVOMIT: `agsarua`, `panagsarua` (JBLM Ilocano course; Ilocano Wikipedia
    "Panagsarua")
  - qDIARRHEA: `agburis`, `buris` (Constantino dictionary)
  - qWEAKNESS: `agkapsot`, `kapsot` (JBLM Ilocano course)
- qNEG: `haanen`, `saannen`, `diakon`, `saanpay`, `haanpay`. These spellings
  are listed in the design annotations but are still unverified; marked
  TODO `[O]`.
- Data is now **29 concepts, 111 surface forms, 22 combination rows**.

### Kept out
- `wenno` (OR): it is not AND, and the PDA has no OR rule yet.
- `nangato` (high): no suitable class; mapping it to severity would be a
  semantic decision.
- `sipug`/`angid`, `nalalo`: rejected or unconfirmed by the verifiers.
- Disease names outside the fever-symptom scope (`kamoras`, `trangkaso`,
  `tuko`, `sarut`, `angkit`).

### Verification
- SQL loads in SQLite with no duplicate surface forms.
- `dart test` 18 pass (new cases C23-C26: difficulty breathing, agburis,
  agkapsot, agsarua).
- `flutter test` 6 pass.
- `LingGaling.exe` and the web build rebuilt; `LingGaling-Web.zip` refreshed
  (14 MB).

## Update 7: new logo design

The user supplied a new logo: a green rounded badge with a white leaf outline
and a cyan ECG pulse.

- `tool/generate_brand_assets.ps1` redraws it (green `#1F9E80`, cyan
  `#5BCFE3`) and regenerates all Android mipmaps, the 15 iOS AppIcon sizes,
  the web icons/favicon and the header `logo.png`.
- The app header clips the badge to a 12 dp rounded square.
- `flutter test` 6 pass; the web build and `LingGaling-Web.zip` were
  refreshed.

## Update 8: Android APK

The user asked for the app file to send to groupmates.

- Installed a temporary JDK 17 and Android SDK (platform 36, build-tools
  36.0.0) under `%TEMP%\opencode`; nothing was installed system-wide.
- `flutter build apk --release` succeeded after ~20 minutes (first Gradle run,
  including an NDK download): `app-release.apk`, 45.7 MB universal APK.
- Copied to `C:\Users\admin\Desktop\LingGaling.apk`.
- Checked with `aapt2`/`apksigner`: package `com.linggaling.linggaling_app`,
  signed with the Android debug certificate. It can be sideloaded, but a real
  release key is still needed for store distribution.
- No device or emulator was available, so the APK was not installed and run
  on Android here.

## Update 9: abdominal pain term + documentation set

- Added `abdominal pain` (exact) for qPAIN + qABD, so `sakit ti buksit` and
  `sakit ti tian` resolve instead of returning TERM_PENDING. Evaluation cases
  C02/C03 were updated. If the group prefers the plain `stomach ache`, it is
  one row in `db/seed_combinations.sql`.
- Built the two documentation PDFs in `docs/` from the design-bible structure:
  - `LingGaling-App-Design-Bible.pdf` (10 pages): introduction, concept,
    function, automata design, implementation/tech stack, UI/UX elements and
    screenshots of the functions.
  - `LingGaling-Automata-and-Lexicon.pdf` (5 pages): full automata diagram,
    the word list with annotations, suggested new functions, and the GitHub
    note.
  - `tool/build_docs.py` generates the HTML from `db/*.sql` (so the word list
    cannot drift from the engine); the HTML and screenshots sit beside the
    PDFs and are printed with headless Chrome.
- Rebuilt the APK, web bundle and CLI with the new term and refreshed `dist/`.
- Pushed to GitHub.

## Update 11: history, copy as text, refreshed docs, group paper

- Added **input history** to the app (shared_preferences; localStorage on
  web): the last 20 inputs are saved, listed under "Recent", tappable to
  reuse, and clearable.
- Added **Copy as text** on accepted results.
- Both were the remaining suggested functions; the "Suggested New Functions"
  section was removed from the Automata and Lexicon document.
- Refreshed every documentation screenshot from the current build.
- Added evaluation cases C27-C40 for the 14 headache/stomachache phrase
  variants (`nasakit` / `sakit` / `agsakit` + optional `ti` / `nga` +
  `ulo`/`ulok` / `buksit`). They already resolve through the automaton
  (predicate + optional function word + body part), so no new lexicon rows
  were needed.
- New document `docs/LingGaling-Group5-Project-Documentation.pdf` in the
  group paper format: title page, System Architecture (automaton plus the
  phrase table), Pseudocode, Image Documentation, Code Implementation
  (screenshot, snippets, breakdown), Calendar of Activities, Contribution
  Matrix and References. Generated by `tool/build_group_paper.py`.
- 9 app widget tests and 18 engine tests pass.

## Update 12: design bible v2 applied to the UI

The user sent the full Design Bible HTML export and asked to apply its
principles to the UI.

- Unpacked the bundled board (Foundations, Logo, Icons, Components,
  Typography, Motion and the screen boards) and applied it:
  - New **Start screen** with the launch motion (leaf draws, pulse draws,
    name fades, Start button rises) and a press scale of 0.98.
  - New **Settings screen**: Appearance (System / Light / Dark), Text size
    (100-200%), Reduce motion and About. Persisted with shared_preferences and
    applied through MaterialApp (themeMode, textScaler, disableAnimations).
  - The logo is now a Flutter CustomPainter (heart-shaped leaf + pulse) with
    the bible's variants: text-color leaf + peach pulse on dark, #14194D leaf
    + teal pulse on light. It replaces the PNG in the header.
  - App icons regenerated in green #1D9E75 with a white leaf and peach pulse.
  - Light-theme cards get the soft shadow, chips use 1.5dp outlines, and the
    recent/result/settings cards share one surface decoration.
- 12 app widget tests pass (start navigation, settings persistence, history,
  copy, dark theme).

## Update 13: train-station tracer

- Added an optional **Train station** automaton view under Settings >
  Automaton view (next to the notebook switch), keeping the standard view.
- The map draws the PDA trace as a metro map: the input route as the main
  line, the waiting stack as a branch line while it is not empty, a closed
  dashed line for a rejected route, and a train marker at the current
  station. Tapping a station jumps to that step; prev/play/next still work.
- Settings also gained a **Notebook** switch to show or hide the recent
  inputs on the translate screen.
- 13 app widget tests pass.

## Update 14: design bible layout and motion applied

The user asked for the UI and animation from the Design Bible.

- **Start** now matches the board: gradient background, 120dp mark, serif
  40/48 title, gradient rule, subtitle, version, a bottom Start pill and the
  offline caption. Launch motion: leaf draws, pulse draws, name fades, button
  rises; the button presses to 0.98.
- **Main** restructured: a hamburger drawer (Automata, Notebook, Settings,
  About, Back), a header with the mark and "LingGaling" 20/28, the Result card
  on top with a copy icon, the Ilocano input card, and the action row
  Clear / How it works / Translate above the footer.
- **Settings** restyled to the board: Appearance segmented, text size slider
  with percentage, reduce motion switch, plus the automaton view and notebook
  options.
- The **pulse sweep** plays over the result card for 350 ms when a new answer
  lands; the Start to Main route fades and the logo flies with a Hero.
  Reduce motion disables all movement.
- 13 app widget tests pass.

## Update 15: automata map and about link

- Added a full **automaton map** (Automata in the drawer): every concept is a
  station with its class, term and surface forms on a trunk line with
  class-colored branches, plus the unknown-word state and the PDA states. It
  is a pan-and-zoom InteractiveViewer with a class legend and a Recenter
  button.
- About (Settings and the dialog) now has a short introduction and the
  GitHub link (url_launcher).
- 14 app widget tests pass.

## Update 16: Linux support (branch feature/linux-support)

Pull-request branch adding Linux builds and setup; Windows and Android files
were left untouched.

- **Linux CLI** (`tool/build_cli_linux.sh`): `build` / `install` /
  `uninstall` commands that compile `engine/bin/linggaling.dart` with
  `dart compile exe` into `dist/LingGaling` and optionally copy it to
  `~/.local/bin`. No sudo. Decisions:
  - Same entry point and seed file as the Windows CLI, so the output format
    and the exit code are identical by construction (the source never calls
    `exit()`, so every path exits 0 - kept on purpose, even though error
    codes like `BLOCKED_IDIOM` could map to non-zero).
  - The word bank was already compiled in (`bin/seed_data.g.dart`), so the
    binary runs from any working directory with no SDK and no files on
    disk; only the doc comment in `engine/bin/linggaling.dart` was updated.
  - The binary itself is gitignored (`dist/LingGaling`) and not committed.
- **`start-web.sh`**: Linux counterpart of `Start LingGaling.bat`; serves
  `app/build/web` (or an extracted web zip) with `python3 -m http.server`
  bound to 127.0.0.1.
- **`tool/`**: nothing rewritten. `generate_brand_assets.ps1` is the only
  Windows-only file and is not needed to build or run (icons are already
  generated and committed); `sync_db_assets.dart` and the Python doc tools
  are portable.
- **`scripts/setup.sh`**: checks git/Dart/Flutter plus the desktop
  toolchain, prints the exact `dnf` and `apt` lines for whatever is missing
  instead of installing, then runs `pub get` in `engine/` and `app/` and
  both test suites (`--check` for the report only). Toolchain list follows
  the current flutter.dev Linux setup docs (clang, cmake, ninja-build,
  pkg-config, libgtk-3-dev, libstdc++-12-dev) with Fedora package names
  plus `sqlite-libs`/`libsqlite3-0` and `python3` for the local scripts.
- **Linux desktop target**: `flutter create --platforms=linux` in `app/`,
  plus `sqflite_common_ffi` so `SqliteLexiconRepository` works where there
  is no native sqflite plugin. Decisions:
  - The FFI setup lives behind a conditional import
    (`data/desktop_sqlite.dart` vs `desktop_sqlite_io.dart`) so the web
    build never compiles `dart:ffi` code and keeps using the embedded seed.
  - On Linux the database directory is `$XDG_DATA_HOME/linggaling`
    (`~/.local/share/linggaling/`) because the FFI default
    `getDatabasesPath()` resolves `.dart_tool/...` against the current
    working directory, which would reseed a new database per launch folder.
  - Flutter create's boilerplate (app `README.md`, counter `widget_test.dart`,
    `analysis_options.yaml` including a missing `flutter_lints`) was removed;
    only the runner, `.metadata` and the pubspec change were kept.
- README: new **Linux** section (prerequisites for Fedora and Ubuntu/Debian,
  CLI build/install, desktop run, web launcher) and Linux rows in the demo
  table; all Windows instructions kept as they were.

### Verification

- `cd engine && dart test`: 18 pass. `cd app && flutter test`: 14 pass.
- Linux CLI built and smoke-tested from `/tmp`: the three demo phrases
  (fever negated + cephalalgia severe, `ERROR: BLOCKED_IDIOM`,
  `NOT RECOGNIZED` with `Recognized: ulo (head)` / `Ignored: panagsakit`),
  plus missing argument (interactive banner), empty string
  (`NOT RECOGNIZED: EMPTY_INPUT`), UTF-8/special characters, multi-argument
  join and the interactive prompt - all exit 0, matching the Windows source.
- `flutter build web` and `flutter analyze` pass (only pre-existing infos).
- `flutter build linux` succeeds; the app launches and creates the seeded
  database (29 concepts / 111 entries / 22 combinations) at
  `~/.local/share/linggaling/linggaling_v1.db`.
- Not verified here: Windows/Android builds (no Windows machine), and the
  `.exe` itself cannot be executed on Linux (compared against the source).
