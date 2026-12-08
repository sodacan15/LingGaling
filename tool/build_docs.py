#!/usr/bin/env python3
"""Builds the two documentation documents from db/*.sql.

Outputs (in docs/):
  LingGaling-App-Design-Bible.html
  LingGaling-Automata-and-Lexicon.html

The HTML files are printed to PDF with headless Chrome.
"""

import html
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
DB = ROOT / "db"
DOCS = ROOT / "docs"

# ---------------------------------------------------------------------------
# SQL seed loading (quote-aware, same rules as the engine/test loader)
# ---------------------------------------------------------------------------


def split_statements(sql):
    statements, buf = [], []
    in_quotes = in_comment = False
    i = 0
    while i < len(sql):
        ch = sql[i]
        if in_comment:
            if ch == "\n":
                in_comment = False
                buf.append(ch)
            i += 1
            continue
        if in_quotes:
            buf.append(ch)
            if ch == "'":
                if i + 1 < len(sql) and sql[i + 1] == "'":
                    buf.append(sql[i + 1])
                    i += 2
                    continue
                in_quotes = False
            i += 1
            continue
        if ch == "-" and i + 1 < len(sql) and sql[i + 1] == "-":
            in_comment = True
            i += 2
            continue
        if ch == "'":
            in_quotes = True
            buf.append(ch)
            i += 1
            continue
        if ch == ";":
            statements.append("".join(buf).strip())
            buf = []
            i += 1
            continue
        buf.append(ch)
        i += 1
    tail = "".join(buf).strip()
    if tail:
        statements.append(tail)
    return statements


def parse_values(source):
    values, buf = [], []
    in_quotes = False
    i = 0
    while i < len(source):
        ch = source[i]
        if in_quotes:
            if ch == "'":
                if i + 1 < len(source) and source[i + 1] == "'":
                    buf.append("'")
                    i += 2
                    continue
                in_quotes = False
            else:
                buf.append(ch)
        elif ch == "'":
            in_quotes = True
        elif ch == ",":
            values.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
        i += 1
    values.append("".join(buf).strip())
    return [None if v.upper() == "NULL" else v for v in values]


def load_seed():
    concepts, entries, combos = {}, [], []
    for name in ("seed_concepts.sql", "seed_lexicon.sql", "seed_combinations.sql"):
        sql = (DB / name).read_text(encoding="utf-8")
        for statement in split_statements(sql):
            match = re.match(
                r"INSERT\s+INTO\s+(\w+)\s*\(([^)]*)\)\s*VALUES\s*\((.*)\)",
                statement,
                re.S | re.I,
            )
            if not match:
                continue
            table = match.group(1).lower()
            columns = [c.strip() for c in match.group(2).split(",")]
            row = dict(zip(columns, parse_values(match.group(3))))
            if table == "concept":
                concepts[row["concept_id"]] = row
            elif table == "lexicon_entry":
                entries.append(row)
            elif table == "combination":
                combos.append(row)
    return concepts, entries, combos


# ---------------------------------------------------------------------------
# Shared data helpers
# ---------------------------------------------------------------------------

CONCEPT_NOTES = {
    "qHEAD": "Proposal entry. Head gloss inferred from headache usage.",
    "qABD": "Proposal entry. Sources say belly/stomach; abdomen is the output term.",
    "qBODY": "Proposal entry. Also means share or portion.",
    "qPAIN": "Proposal entry. Also sickness/illness; pain when na- is added.",
    "qHOT": "Proposal entry. napudot ti ulo (hot-tempered) is a blocked idiom.",
    "qFEVER": "Proposal entry, best supported.",
    "qCOUGH": "Proposal entry. ubbo was dropped (Tagalog loan); uyek only.",
    "qNEG": "Proposal entry. Includes unverified spellings from the annotations.",
    "qSEV": "Proposal entry. nadagsen confirmed by Verifier 2; unay follows the word.",
    "qMILD": "Proposal entry. bassit = small/few; 'mild' is a group inference.",
    "qFUNC": "Proposal entry. Never an unknown word.",
    "qAND": "Proposal entry. wenno (or) is deliberately not mapped here.",
    "qBUT": "Proposal entry.",
    "qCONJ": "Verified word, class open; default x. Behaves like 'but'.",
    "qCOLD": "Proposed entry.",
    "qCHILL": "Proposed entry. Includes the panagliamis spelling from source C2.",
    "qRASH": "Proposed entry.",
    "qVOMIT": "Annotated working document v1, verifier glosses (panagsarwa, panagbakwar).",
    "qDIARRHEA": "Annotated working document v1, verifier glosses; takki confirmed in the dictionary.",
    "qWEAKNESS": "Annotated working document v1, verifier gloss.",
    "qFATIGUE": "Annotated working document v1, verifier gloss.",
    "qBLEEDGUMS": "Annotated working document v1, verifier gloss.",
    "qNOSEBLEED": "Annotated working document v1, verifier gloss.",
    "qJOINT": "Annotated working document v1, verifier gloss.",
    "qMUSCLE": "Annotated working document v1, verifier gloss. piskel is Ilocano; masel is borrowed.",
    "qDRYCOUGH": "Annotated working document v1, verifier gloss.",
    "qJAUNDICE": "Annotated working document v1, verifier gloss.",
    "qREDEYE": "Annotated working document v1, verifier gloss.",
    "qDYSPNEA": "Annotated working document v1, section 4.2, verifier glosses.",
}

CLASS_LEGEND = {
    "b": "body part",
    "p": "predicate (pain, hot)",
    "s": "self-contained symptom",
    "mn": "negation",
    "ms": "severe",
    "ml": "mild",
    "f": "function word (skipped)",
    "c": "and",
    "x": "but / because",
}

PALETTE = [
    ("bg", "#0C0827", "#F3F6FA"),
    ("surface", "#14194D", "#FFFFFF"),
    ("surfaceHigh", "#25387A", "#E6ECF6"),
    ("text", "#EEF0FF", "#14194D"),
    ("textMuted", "#B9BCE8", "#4A4F85"),
    ("primary", "#4FBDC3", "#0E7C74"),
    ("accent", "#A9A3F0", "#4B43A8"),
    ("success", "#21EA96", "#13795B"),
    ("warning", "#E8B07A", "#8A4B1F"),
    ("error", "#F29BB8", "#A3294F"),
    ("outline", "#7F87D9", "#6B73A8"),
    ("header", "#0C0827 to #25387A", "#14194D to #0E7C74"),
]


def e(value):
    return html.escape("" if value is None else str(value))


def combo_label(row):
    if row["status"] == "blocked":
        return "blocked"
    term = row["term"]
    mapping = row["mapping_type"]
    if term is None:
        return "term pending"
    if mapping:
        return f"{term} ({mapping})"
    return term


def lexicon_table(concepts, entries, combos):
    forms = {}
    for entry in entries:
        forms.setdefault(entry["concept_id"], []).append(entry["surface_form"])

    rows = []
    for cid, concept in concepts.items():
        mappings = []
        for row in combos:
            if row["symptom_concept"] == cid:
                mappings.append(combo_label(row))
            elif row["predicate_concept"] == cid or row["body_concept"] == cid:
                key = f'{row["predicate_concept"]}+{row["body_concept"]}'
                mappings.append(f"{key} &rarr; {combo_label(row)}")
        rows.append(
            "<tr>"
            f"<td><b>{e(cid)}</b></td>"
            f"<td class='c'>{e(concept['token_class'])}</td>"
            f"<td>{e(concept['term'])}</td>"
            f"<td>{', '.join(e(f) for f in forms.get(cid, []))}</td>"
            f"<td>{'<br>'.join(mappings) if mappings else '<span class=muted>-</span>'}</td>"
            f"<td class='small'>{e(CONCEPT_NOTES.get(cid, ''))}</td>"
            "</tr>"
        )
    return "\n".join(rows)


# ---------------------------------------------------------------------------
# CSS
# ---------------------------------------------------------------------------

CSS = """
@page { size: A4; margin: 15mm 14mm 16mm; }
* { box-sizing: border-box; }
body { font-family: "Segoe UI", Arial, sans-serif; color: #1B1F3B; font-size: 10.2pt;
       line-height: 1.5; margin: 0; }
h1, h2, h3 { font-family: Georgia, "Times New Roman", serif; color: #0C2A5A; }
h1 { font-size: 26pt; line-height: 1.15; margin: 0 0 6pt; }
h2 { font-size: 15.5pt; margin: 20pt 0 7pt; padding-bottom: 3pt;
     border-bottom: 2pt solid #1F9E80; page-break-after: avoid; }
h3 { font-size: 11.5pt; margin: 12pt 0 4pt; color: #14194D; page-break-after: avoid; }
p { margin: 4pt 0 7pt; }
ul, ol { margin: 3pt 0 8pt 16pt; padding: 0; }
li { margin: 2pt 0; }
a { color: #0E7C74; text-decoration: none; }
.muted { color: #5A6480; }
.small { font-size: 8.6pt; }
.c { font-family: Consolas, "Courier New", monospace; font-size: 8.8pt; text-align: center; }
code, .mono { font-family: Consolas, "Courier New", monospace; font-size: 8.8pt;
             background: #F0F3F9; padding: 0 2pt; border-radius: 2pt; }
table { width: 100%; border-collapse: collapse; margin: 7pt 0 12pt; font-size: 8.8pt; }
th { background: #14194D; color: #fff; text-align: left; padding: 4pt 5pt;
     font-weight: 600; }
td { border-bottom: 0.5pt solid #C9CEDE; padding: 3.2pt 5pt; vertical-align: top; }
tr:nth-child(even) td { background: #F2F5FA; }
.callout { border-left: 3pt solid #1F9E80; background: #EDF7F4; padding: 7pt 10pt;
           margin: 9pt 0; border-radius: 0 4pt 4pt 0; }
.warn { border-left-color: #B26A1B; background: #FBF3E9; }
.cover { text-align: center; padding-top: 30mm; page-break-after: always; }
.cover .logo { width: 118pt; border-radius: 18pt; }
.cover .lede { font-family: Georgia, serif; font-size: 15pt; color: #0E7C74;
               margin: 4pt 0 14pt; }
.cover .meta { font-size: 9.5pt; color: #5A6480; }
.contents { margin-top: 20pt; text-align: left; display: inline-block; }
.intro { max-width: 430pt; margin: 18pt auto 0; text-align: left; }
.intro h3 { margin-top: 0; }
.contents td { border: none; background: none !important; padding: 1.5pt 8pt; }
.pill { display: inline-block; border: 0.8pt solid #1F9E80; color: #0E7C74;
        border-radius: 8pt; padding: 0 5pt; font-size: 7.8pt; margin: 0 2pt 2pt 0; }
.pill.warn { border-color: #B26A1B; color: #8A4B1F; }
.pill.err { border-color: #A3294F; color: #A3294F; }
.shot { width: 58%; display: block; margin: 6pt auto 2pt; border: 0.8pt solid #D5DAE6;
        border-radius: 5pt; }
.caption { text-align: center; font-size: 8.6pt; color: #5A6480; margin: 0 0 12pt; }
.kv { font-size: 8.8pt; }
.kv td { border: none; background: none !important; padding: 1.5pt 6pt 1.5pt 0; }
.kv td:first-child { color: #5A6480; width: 74pt; }
.section { page-break-before: always; }
svg { width: 100%; height: auto; margin: 6pt 0 10pt; }
.swatch { display: inline-block; width: 9pt; height: 9pt; border-radius: 2pt;
          border: 0.5pt solid #888; vertical-align: -1pt; margin-right: 3pt; }
.pipeline { display: flex; flex-wrap: wrap; align-items: center; gap: 4pt;
            margin: 8pt 0 10pt; }
.pipeline .box { border: 0.8pt solid #33415C; border-radius: 5pt; padding: 4pt 7pt;
                 font-size: 8.8pt; background: #fff; }
.pipeline .arrow { color: #1F9E80; font-weight: 700; }
"""

# ---------------------------------------------------------------------------
# SVG automata diagram (PDF 2)
# ---------------------------------------------------------------------------

DFA_SVG = """
<svg viewBox="0 0 700 205" xmlns="http://www.w3.org/2000/svg"
     font-family="Segoe UI, Arial" font-size="12">
  <defs>
    <marker id="arr" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto">
      <path d="M0,0 L8,4 L0,8 z" fill="#33415C"/>
    </marker>
  </defs>
  <rect x="10" y="70" width="120" height="44" rx="8" fill="#E8F5F2" stroke="#1F9E80"/>
  <text x="70" y="97" text-anchor="middle" font-weight="600">word w</text>
  <line x1="130" y1="92" x2="214" y2="92" stroke="#33415C" stroke-width="1.5" marker-end="url(#arr)"/>
  <rect x="220" y="62" width="150" height="60" rx="8" fill="#FFFFFF" stroke="#33415C"/>
  <text x="295" y="87" text-anchor="middle">w in lexicon K?</text>
  <text x="295" y="105" text-anchor="middle" fill="#5A6480" font-size="10.5">dictionary lookup</text>
  <line x1="370" y1="80" x2="440" y2="45" stroke="#33415C" stroke-width="1.5" marker-end="url(#arr)"/>
  <text x="394" y="54" fill="#1F9E80" font-weight="600">yes</text>
  <rect x="445" y="16" width="240" height="54" rx="8" fill="#E8F5F2" stroke="#1F9E80"/>
  <text x="565" y="38" text-anchor="middle">q_concept (Moore state)</text>
  <text x="565" y="56" text-anchor="middle" font-family="Consolas, monospace" font-size="10.5">lambda = (class, term)</text>
  <line x1="370" y1="104" x2="440" y2="139" stroke="#33415C" stroke-width="1.5" marker-end="url(#arr)"/>
  <text x="394" y="138" fill="#A3294F" font-weight="600">no</text>
  <rect x="445" y="112" width="240" height="54" rx="8" fill="#FDEEF3" stroke="#A3294F"/>
  <text x="565" y="134" text-anchor="middle">q_bottom</text>
  <text x="565" y="152" text-anchor="middle" font-family="Consolas, monospace" font-size="10.5">lambda = bottom (UNKNOWN_WORD)</text>
  <text x="10" y="193" fill="#5A6480" font-size="10.5">Every state has the same transitions, so the DFA is a word -&gt; (state, class, term) dictionary.</text>
</svg>
"""

PDA_SVG = """
<svg viewBox="0 0 700 265" xmlns="http://www.w3.org/2000/svg"
     font-family="Segoe UI, Arial" font-size="12">
  <defs>
    <marker id="arr2" markerWidth="8" markerHeight="8" refX="7" refY="4" orient="auto">
      <path d="M0,0 L8,4 L0,8 z" fill="#33415C"/>
    </marker>
  </defs>
  <circle cx="95" cy="140" r="34" fill="#FFFFFF" stroke="#33415C" stroke-width="1.5"/>
  <text x="95" y="145" text-anchor="middle" font-weight="600">q0</text>
  <text x="95" y="190" text-anchor="middle" font-size="10.5" fill="#5A6480">READ</text>
  <path d="M 70 111 C 48 68, 142 68, 120 111" fill="none" stroke="#33415C"
        stroke-width="1.5" marker-end="url(#arr2)"/>
  <text x="95" y="58" text-anchor="middle" font-size="10.5">R1 m &#183; R2 p &#183; R3 f</text>

  <line x1="129" y1="140" x2="261" y2="140" stroke="#33415C" stroke-width="1.5" marker-end="url(#arr2)"/>
  <text x="195" y="130" text-anchor="middle" font-size="10.5">R4 b, p/&#949; &#183; R5 s</text>

  <circle cx="305" cy="140" r="34" fill="#FFFFFF" stroke="#33415C" stroke-width="1.5"/>
  <text x="305" y="145" text-anchor="middle" font-weight="600">q1</text>
  <text x="305" y="190" text-anchor="middle" font-size="10.5" fill="#5A6480">CLOSE</text>
  <path d="M 280 111 C 258 68, 352 68, 330 111" fill="none" stroke="#33415C"
        stroke-width="1.5" marker-end="url(#arr2)"/>
  <text x="305" y="58" text-anchor="middle" font-size="10.5">R6 &#949;, m/&#949;</text>

  <line x1="339" y1="140" x2="471" y2="140" stroke="#33415C" stroke-width="1.5" marker-end="url(#arr2)"/>
  <text x="405" y="130" text-anchor="middle" font-size="10.5">R9 &#949;, Z0/Z0</text>

  <circle cx="515" cy="140" r="34" fill="#FFFFFF" stroke="#33415C" stroke-width="1.5"/>
  <circle cx="515" cy="140" r="29" fill="none" stroke="#33415C" stroke-width="1.5"/>
  <text x="515" y="145" text-anchor="middle" font-weight="600">q2</text>
  <text x="515" y="190" text-anchor="middle" font-size="10.5" fill="#5A6480">ACCEPT</text>

  <path d="M 305 174 C 305 232, 95 232, 95 174" fill="none" stroke="#33415C"
        stroke-width="1.5" marker-end="url(#arr2)"/>
  <text x="200" y="248" text-anchor="middle" font-size="10.5">R7 c, Z0/Z0 &#183; R8 x, Z0/Z0</text>
</svg>
"""


# ---------------------------------------------------------------------------
# Document 1 - App Design Bible
# ---------------------------------------------------------------------------


def build_doc1(concepts, entries, combos):
    n_concepts = len(concepts)
    n_forms = len(entries)
    n_combos = len(combos)

    input_badges = f"""
    <p><span class="pill">Moore DFA</span><span class="pill">PDA</span>
    <span class="pill">Deterministic</span><span class="pill">On-device</span>
    <span class="pill">Ilocano</span></p>
    """

    concept = f"""
    <h2>Concept</h2>
    <p>LingGaling translates typed Ilocano symptom terms and short descriptions
    about fever-related illness into standardized medical terms. It runs fully
    on the device and is deterministic and rule-based: a <b>Moore DFA</b>
    recognizes words, a <b>pushdown automaton</b> checks phrase structure and
    keeps negation and severity attached to the right symptom, and a
    <b>resolver</b> maps each accepted clause through a combination table.</p>
    <p>Why automata: the word layer is a finite lexicon, and the phrase layer
    needs a stack because Ilocano is predicate-first (modifiers and predicates
    arrive before the body part or symptom they describe) and because negation
    must end at a clause boundary. The design never guesses: unknown words are
    skipped and listed, and invalid structures return <code>NOT RECOGNIZED</code>
    or <code>ERROR</code> with a reason code.</p>
    <p>Scope (v1): typed Ilocano input only, fever-related vocabulary, a result
    with its mapping type, negation and severity, explicit failure results, and
    a separate evaluation script. Out of scope: voice input, other languages,
    diagnosis or treatment advice, accounts, query logging, a lexicon browser
    and affix rules.</p>
    <div class="callout">{n_concepts} concept states, {n_forms} surface forms and
    {n_combos} combination rows are loaded from the bundled SQL seed data.</div>
    """

    function = f"""
    <h2>Function</h2>
    <table>
      <tr><th style="width:38pt">ID</th><th style="width:120pt">Function</th><th>Implementation</th></tr>
      <tr><td>F1</td><td>Input</td><td>One text field for a typed Ilocano term or short description, and a Translate button.</td></tr>
      <tr><td>F2</td><td>Translate</td><td>Runs the pipeline Normalizer &rarr; Tokenizer &rarr; Moore DFA &rarr; PDA &rarr; Resolver and stops at the first failure.</td></tr>
      <tr><td>F3</td><td>Show result</td><td>For each accepted clause: the medical term, its mapping type (exact, synonym, broader), negation and severity.</td></tr>
      <tr><td>F4</td><td>Show failure</td><td><code>NOT RECOGNIZED</code> or <code>ERROR</code> with a reason code, the unknown word when there is one, and the recognized words.</td></tr>
      <tr><td>F5</td><td>Load lexicon</td><td>On Android/iOS the bundled SQL is loaded into SQLite at first launch and read into memory once per session; the web build uses the same seed data in memory.</td></tr>
      <tr><td>F6</td><td>Evaluate</td><td><code>dart test</code> runs the test narratives and writes a results CSV.</td></tr>
    </table>
    <h3>Behaviors added on top of the first draft</h3>
    <ul>
      <li>Unknown words are skipped and listed instead of rejecting the whole input; the recognized words are still shown.</li>
      <li>Spelling variants and synonym forms are separate lexicon rows (no affix rules yet).</li>
      <li>Mapping types are recorded on the combination rows and displayed as chips.</li>
      <li>Recent inputs are saved with shared_preferences, can be tapped to reuse, and can be cleared.</li>
      <li>An accepted result can be copied as text.</li>
      <li>The How it works tab replays the PDA trace step by step.</li>
      <li>Three builds share one codebase: Android APK, desktop web app, and a Windows CLI.</li>
    </ul>
    """

    automata = f"""
    <h2>Automata Design</h2>
    <div class="pipeline">
      <span class="box">raw input</span><span class="arrow">&rarr;</span>
      <span class="box">Normalizer + Tokenizer</span><span class="arrow">&rarr;</span>
      <span class="box">Moore DFA</span><span class="arrow">&rarr;</span>
      <span class="box">PDA</span><span class="arrow">&rarr;</span>
      <span class="box">Resolver</span><span class="arrow">&rarr;</span>
      <span class="box">TranslationResult</span>
    </div>
    <p class="muted small">Failure exits: <code>UNKNOWN_WORD</code> (NOT RECOGNIZED),
    <code>INVALID_STRUCTURE</code> (NOT RECOGNIZED), <code>NO_COMBINATION</code>,
    <code>BLOCKED_IDIOM</code> and <code>TERM_PENDING</code> (ERROR).</p>

    <h3>Moore DFA (word level)</h3>
    <p>Every state has the same transitions, so the DFA is a dictionary lookup
    from a normalized word to <code>(state, class, term)</code>. A word outside
    the lexicon reaches <code>q&perp;</code> and emits &perp;.</p>
    <p class="mono">M = (Q, &Sigma;, &Delta;, &delta;, &lambda;, q0)<br>
    Q = {{q0}} &cup; {{{n_concepts} concept states}} &cup; {{q&perp;}}<br>
    &Sigma; = K &cup; {{*}} &nbsp;&nbsp; (K = lexicon keywords)<br>
    &delta;(q, k) = concept state of k for every q &nbsp;&nbsp; &delta;(q, *) = q&perp;<br>
    &lambda;(q0) = &epsilon; &nbsp; &lambda;(q&perp;) = &perp; &nbsp; &lambda;(q_concept) = (class, term)</p>

    <h3>Pushdown automaton (phrase level)</h3>
    <p class="mono">P = (Q, &Sigma;, &Gamma;, &delta;, q0, Z0, F)<br>
    Q = {{q0 READ, q1 CLOSE, q2 ACCEPT}}<br>
    &Gamma; = {{Z0, mn, ms, ml, p}}</p>
    <table>
      <tr><th style="width:34pt">Rule</th><th style="width:150pt">Transition</th><th>Meaning</th></tr>
      <tr><td>R1</td><td class="mono">q0: m, X/mX &rarr; q0</td><td>Push a modifier</td></tr>
      <tr><td>R2</td><td class="mono">q0: p, X/pX &rarr; q0</td><td>Push a pending predicate</td></tr>
      <tr><td>R3</td><td class="mono">q0: f, X/X &rarr; q0</td><td>Ignore a function word (also in q1)</td></tr>
      <tr><td>R4</td><td class="mono">q0: b, p/&epsilon; &rarr; q1</td><td>Pop the predicate and compose a term</td></tr>
      <tr><td>R5</td><td class="mono">q0: s, X/X &rarr; q1</td><td>Record a self-contained symptom</td></tr>
      <tr><td>R6</td><td class="mono">q1: &epsilon;, m/&epsilon; &rarr; q1</td><td>Pop a modifier and attach it to the clause</td></tr>
      <tr><td>R7</td><td class="mono">q1: c, Z0/Z0 &rarr; q0</td><td>"and" starts a new clause</td></tr>
      <tr><td>R8</td><td class="mono">q1: x, Z0/Z0 &rarr; q0</td><td>"but" (only when the stack is clear)</td></tr>
      <tr><td>R9</td><td class="mono">q1: &epsilon;, Z0/Z0 &rarr; q2</td><td>End of input with a clear stack: accept</td></tr>
    </table>
    <p class="mono">Statement &rarr; Clause | Clause c Statement | Clause x Statement<br>
    Clause &rarr; Mods Core &nbsp; Mods &rarr; &epsilon; | M Mods &nbsp; M &rarr; mn | ms | ml &nbsp; Core &rarr; p b | s</p>
    <p>Rejections: a body part with no pending predicate, a predicate with no body part,
    a symptom while a predicate is pending, a conjunction with a non-empty stack,
    two symptoms in a row, and empty input.</p>

    <h3>Resolver</h3>
    <p>A clause key is <code>predicate+body</code> (e.g. <code>qPAIN+qHEAD</code>)
    or a symptom concept (e.g. <code>qFEVER</code>). A missing row gives
    <code>NO_COMBINATION</code>, a blocked row <code>BLOCKED_IDIOM</code>, and a
    row without a confirmed term <code>TERM_PENDING</code>.</p>
    """

    stack = """
    <h2>Implementation / Tech Stack</h2>
    <table>
      <tr><th style="width:90pt">Layer</th><th style="width:150pt">Choice</th><th>Notes</th></tr>
      <tr><td>Language</td><td>Dart 3</td><td>Records for the DFA/PDA return types.</td></tr>
      <tr><td>Engine</td><td>Pure Dart package (<code>engine/</code>)</td><td>No Flutter imports, no platform channels, no network. Entities, Normalizer, DFA, PDA, Resolver, pipeline and evaluation runner.</td></tr>
      <tr><td>App</td><td>Flutter 3.50</td><td>One codebase for Android, iOS and web. No Android- or iOS-specific app code.</td></tr>
      <tr><td>State</td><td>ChangeNotifier</td><td><code>TranslateController</code> holds the last <code>TranslationTrace</code>.</td></tr>
      <tr><td>Database</td><td>SQLite (<code>sqflite</code>)</td><td>Only the app package touches the plugin, behind <code>LexiconRepository</code>. The SQL stays portable.</td></tr>
      <tr><td>Data</td><td><code>db/*.sql</code></td><td>Single source of truth; copied to app assets and embedded for web/CLI builds.</td></tr>
      <tr><td>Tests</td><td><code>dart test</code> / <code>flutter test</code></td><td>Engine unit tests, evaluation cases, widget tests.</td></tr>
      <tr><td>Builds</td><td>APK, web, Windows CLI</td><td><code>flutter build apk</code>, <code>flutter build web</code>, <code>dart compile exe</code>.</td></tr>
      <tr><td>Version control</td><td>GitHub</td><td><code>github.com/sodacan15/LingGaling</code></td></tr>
    </table>
    """

    uiux = f"""
    <h2>UI/UX Elements</h2>
    <h3>Palette (dark follows the system)</h3>
    <table>
      <tr><th style="width:80pt">Token</th><th style="width:130pt">Dark</th><th style="width:130pt">Light</th></tr>
      {''.join(f"<tr><td>{e(name)}</td><td><span class='swatch' style='background:{dark.split(' ')[0]}'></span>{e(dark)}</td><td><span class='swatch' style='background:{light.split(' ')[0]}'></span>{e(light)}</td></tr>" for name, dark, light in PALETTE)}
    </table>
    <p class="small muted">The design bible prints the dark text token as <code>#EEOFF</code>;
    that is a typo for <code>#EEF0FF</code>, which is what the app uses.</p>

    <h3>Typography</h3>
    <ul>
      <li><b>Inter</b> for UI text: title 22/28 semibold, body 16/24, label 14/20 medium, caption 12/16.</li>
      <li><b>Source Serif 4</b> for the Ilocano input (20/28) and result terms (28/36 semibold).</li>
      <li>Monospace 13/20 for the technical trace.</li>
    </ul>

    <h3>Shape, space and motion</h3>
    <ul>
      <li>Pills for chips and segmented controls, 24 dp cards, 28 dp input, 48 dp touch targets.</li>
      <li>8 dp grid: 4, 8, 12, 16, 20, 24, 32.</li>
      <li>Motion 100/200/300/500 ms, easeOutCubic in, easeInCubic out, easeInOutCubic for movement. No bounce, shake or flashing.</li>
    </ul>

    <h3>Components</h3>
    <ul>
      <li><b>Header</b>: gradient bar with the logo badge, "LingGaling" and "Ilocano to medical terms".</li>
      <li><b>Input card</b>: serif text field with a floating label.</li>
      <li><b>Translate button</b>: full-width primary pill.</li>
      <li><b>Result / How it works</b> and <b>Plain / Technical</b>: segmented pills.</li>
      <li><b>Status cards</b>: Translated (check), Not recognized (help), Error (error) with serif terms and chips (Negated, Severe/Mild, Exact/Synonym/Broader/Mapping pending).</li>
      <li><b>Trace stepper</b>: prev / play / next, token chips, and Token / Rule / State / Stack details.</li>
      <li><b>Footer</b>: "For decision support only. Not a diagnosis."</li>
    </ul>
    <h3>Navigation and screens</h3>
    <ul>
      <li><b>Start</b>: the mark, "LingGaling", "Ilocano to medical terms", "v1.0 draft", a Start button, and "Works offline. Inputs stay on your device." The launch motion draws the leaf, then the pulse, fades the name in and raises the button.</li>
      <li><b>Settings</b>: Appearance (System / Light / Dark), Text size (100 to 200%), Reduce motion, and About ("Works offline. Inputs stay on your device." / "Not a diagnosis"). Settings persist on the device.</li>
      <li><b>Translate</b>: the header has the menu, the mark and "LingGaling"; the Result card sits on top with a copy icon, then the Ilocano input card, then the action row (Clear / How it works / Translate) and the footer. The drawer holds Automata, Notebook, Settings, About and Back. How it works is a mode with Result / How it works, Plain / Technical, the stage cards and the step player.</li>
      <li><b>Automaton view</b> (Settings): Standard shows the pipeline stage cards; Train station draws the same trace as a metro map - the input as the main line, the waiting stack as a branch line, a rejected route as a closed dashed line, and a train at the current station. Tapping a station jumps to that step.</li>
      <li><b>Notebook</b> (Settings): show or hide the recent inputs.</li>
      <li><b>Automata map</b>: the Automata drawer item opens the whole automaton as a pan-and-zoom map - every concept is a station with its class, term and surface forms, plus the unknown-word state and the PDA states, a class legend and a Recenter button.</li>
      <li><b>About</b>: a short introduction and the GitHub link (github.com/sodacan15/LingGaling) in Settings and the About dialog.</li>
    </ul>

    <h3>Logo</h3>
    <p>A heart-shaped leaf for healing with a pulse line for signal and speech.
    On dark, the leaf takes the text color and the pulse is peach (#FEC9B7); on
    light the leaf is #14194D and the pulse #0E7C74; the app icon is green
    (#1D9E75) with a white leaf and a peach pulse. Keep 25% clear space, use
    24dp minimum, and never stretch, rotate or shadow the mark.</p>

    <h3>Motion</h3>
    <p>100, 200, 300 and 500 ms; enter easeOutCubic, exit easeInCubic, move
    easeInOutCubic. One focal motion at a time, 30 to 40% overlap, 40 to 60 ms
    stagger. No bounce, shake or flashing. Reduce motion swaps movement for an
    instant change while keeping color changes.</p>

    <p>The layout is phone-first with a 560 dp maximum content width, so the same
    screen works on mobile and on desktop web.</p>
    """

    screens = """
    <h2>Screenshots of Functions</h2>
    <img class="shot" src="assets/screen_start.jpg" alt="Start screen">
    <p class="caption">Start: the mark, the name and the Start button. Works offline; inputs stay on the device.</p>
    <img class="shot" src="assets/screen_main.jpg" alt="Main screen">
    <p class="caption">Main screen: Ilocano input, Translate, Result / How it works.</p>
    <img class="shot" src="assets/screen_translated.jpg" alt="Translated">
    <p class="caption">Translated: fever (negated, exact) and cephalalgia (severe, synonym).</p>
    <img class="shot" src="assets/screen_not_recognized.jpg" alt="Not recognized">
    <p class="caption">Not recognized: invalid structure; recognized and ignored words are listed.</p>
    <img class="shot" src="assets/screen_error.jpg" alt="Error">
    <p class="caption">Error: napudot ti ulo is a blocked idiom.</p>
    <img class="shot" src="assets/screen_how_plain.jpg" alt="How it works, plain">
    <p class="caption">How it works, plain: the four pipeline stages.</p>
    <img class="shot" src="assets/screen_how_technical.jpg" alt="How it works, technical">
    <p class="caption">How it works, technical: PDA step details (rule, state, stack).</p>
    """

    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<title>LingGaling App Design Bible</title><style>{CSS}</style></head>
<body>
<section class="cover">
  <img class="logo" src="assets/logo.png" alt="LingGaling logo">
  <h1>LingGaling App Design Bible</h1>
  <p class="lede">Ilocano to medical terms</p>
  {input_badges}
  <p class="meta">PDF 1 of the documentation set &middot; Draft v0.2 &middot; December 8, 2026</p>
  <p class="meta">COSC 302 Automata and Language Theory &middot; BSCS 3-5 &middot; PUP Sta. Mesa</p>
  <p class="meta">Prepared with OpenCode from the App Design Guide, the Design Bible
  and the annotated working document.</p>
  <div class="callout" style="display:inline-block;text-align:left;margin-top:14pt">
    Feasibility prototype for decision support only. <b>Not a diagnosis.</b></div>
  <div class="intro">
    <h3>Introduction</h3>
    <p>LingGaling translates typed Ilocano symptom terms and short descriptions of
    fever-related illness into standardized medical terms, fully on device. This
    document describes the concept, the functions, the automata behind it, the
    implementation and tech stack, the UI/UX elements, and the screens of the
    current build. It is based on the App Design Guide, the Design Bible and the
    annotated working document, and reflects the code in this repository.</p>
  </div>
</section>
{concept}
{function}
{automata}
{stack}
{uiux}
{screens}
</body></html>
"""


# ---------------------------------------------------------------------------
# Document 2 - Automata and Lexicon
# ---------------------------------------------------------------------------


def build_doc2(concepts, entries, combos):
    table = lexicon_table(concepts, entries, combos)
    legend = " &middot; ".join(
        f"<b>{e(k)}</b> {e(v)}" for k, v in CLASS_LEGEND.items()
    )

    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<title>LingGaling Automata and Lexicon</title><style>{CSS}</style></head>
<body>
<section class="cover">
  <img class="logo" src="assets/logo.png" alt="LingGaling logo">
  <h1>LingGaling Automata and Lexicon</h1>
  <p class="lede">Formal machines, words and annotations</p>
  <p class="meta">PDF 2 of the documentation set &middot; Draft v0.2 &middot; December 8, 2026</p>
  <p class="meta">COSC 302 Automata and Language Theory &middot; BSCS 3-5 &middot; PUP Sta. Mesa</p>
</section>

<h2>Full Automata Diagram</h2>
<h3>Word level: Moore DFA</h3>
{DFA_SVG}
<h3>Phrase level: pushdown automaton</h3>
{PDA_SVG}
<p>The DFA reads one word at a time and emits one <code>(class, term)</code>
token. The PDA then reads the token classes and uses its stack for pending
modifiers and predicates. The Resolver turns accepted clauses into medical
terms.</p>

<h2>List of Words Used and Annotations</h2>
<p>All rows come directly from <code>db/*.sql</code> ({len(concepts)} concepts,
{len(entries)} surface forms, {len(combos)} combination rows). Class legend:
{legend}.</p>
<table>
  <tr><th style="width:58pt">Concept</th><th style="width:20pt">Cls</th>
      <th style="width:70pt">DFA term</th><th style="width:150pt">Surface forms</th>
      <th style="width:95pt">Combination</th><th>Annotation</th></tr>
{table}
</table>
<div class="callout warn">
  <b>Status note.</b> The annotated working document (v1, Nov 29 2026) says no
  entry has been checked by a native Ilocano speaker yet, and the combined
  terms and mapping types are still open decisions for the group. Entries with
  no confirmed term are stored as NULL and resolve to <code>TERM_PENDING</code>.
</div>

<h2>After Doing: Push to GitHub</h2>
<p>Documentation and build artifacts are pushed to
<code>github.com/sodacan15/LingGaling</code> (branch <code>main</code>) with a
descriptive commit message. The repository contains the engine, the Flutter
app, the evaluation cases and a <code>dist/</code> folder with the APK, the web
bundle and the CLI executable.</p>

</body></html>
"""


def main():
    concepts, entries, combos = load_seed()
    DOCS.mkdir(exist_ok=True)
    (DOCS / "LingGaling-App-Design-Bible.html").write_text(
        build_doc1(concepts, entries, combos), encoding="utf-8"
    )
    (DOCS / "LingGaling-Automata-and-Lexicon.html").write_text(
        build_doc2(concepts, entries, combos), encoding="utf-8"
    )
    print(f"concepts={len(concepts)} forms={len(entries)} combinations={len(combos)}")
    print("Wrote docs/LingGaling-App-Design-Bible.html")
    print("Wrote docs/LingGaling-Automata-and-Lexicon.html")


if __name__ == "__main__":
    main()
