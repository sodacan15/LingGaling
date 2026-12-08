#!/usr/bin/env python3
"""Builds the Group 5 project paper (PUP format) from db/*.sql and the repo code.

Output: docs/LingGaling-Group5-Project-Documentation.html
The HTML is printed to PDF with headless Chrome.
"""

import html

from build_docs import CSS, DFA_SVG, DOCS, PDA_SVG, ROOT, e, load_seed

# ---------------------------------------------------------------------------
# Paper-specific styles (added on top of the shared CSS)
# ---------------------------------------------------------------------------

GROUP_CSS = """
@page { size: A4; margin: 16mm 15mm 18mm; }
body { font-family: "Times New Roman", Georgia, serif; font-size: 10.8pt; line-height: 1.45; }
h1, h2, h3 { font-family: "Times New Roman", Georgia, serif; color: #14194D; }
h2 { border-bottom: 1pt solid #7A0019; }
.pup-head { text-align: center; border-bottom: 1.2pt solid #7A0019; padding-bottom: 5pt; margin-bottom: 14pt; }
.pup-head .republic { font-size: 9.5pt; }
.pup-head .name { color: #7A0019; font-weight: bold; font-size: 12pt; }
.pup-head .college { color: #0C2A5A; font-weight: bold; font-size: 10.5pt; }
.title-page { border: 1pt solid #333; padding: 24pt 30pt; text-align: center; page-break-after: always; }
.title-page .seal { width: 44pt; height: 44pt; border-radius: 50%; background: #F7E8C8;
  border: 2pt solid #7A0019; color: #B8860B; font-size: 22pt; line-height: 44pt;
  margin: 0 auto 8pt; }
.title-page .univ { font-weight: bold; font-size: 12pt; letter-spacing: 0.4pt; }
.title-page .paper-title { font-size: 15.5pt; font-weight: bold; margin: 34pt 0 26pt; line-height: 1.35; }
.title-page p { margin: 10pt 0; }
.title-page .members { line-height: 1.4; }
.code { background: #F4F6FA; border: 0.6pt solid #C9CEDE; border-radius: 3pt;
  padding: 6pt 8pt; font-size: 7.7pt; line-height: 1.35; white-space: pre-wrap;
  font-family: Consolas, "Courier New", monospace; }
.gantt { margin: 8pt 0 12pt; }
.g-row { display: flex; align-items: center; margin: 2pt 0; }
.g-label { width: 180pt; font-size: 8pt; flex: none; padding-right: 6pt; }
.g-track { position: relative; flex: 1; height: 9pt; background: #EEF1F7; border-radius: 2pt; }
.g-bar { position: absolute; top: 0; height: 9pt; border-radius: 2pt; }
.g-research { background: #2F8F7F; }
.g-validation { background: #D9A441; }
.g-development { background: #3B5BA9; }
.g-testing { background: #B23A3A; }
.g-axis { display: flex; margin-left: 186pt; font-size: 7.2pt; color: #666; }
.g-axis span { flex: 1; }
.legend span { margin-right: 10pt; font-size: 8pt; }
.legend i { display: inline-block; width: 8pt; height: 8pt; border-radius: 2pt; margin-right: 3pt; }
.refs p { font-size: 8.8pt; text-indent: -16pt; margin-left: 16pt; }
"""

PUP_HEAD = """
<div class="pup-head">
  <div class="republic">Republic of the Philippines</div>
  <div class="name">POLYTECHNIC UNIVERSITY OF THE PHILIPPINES</div>
  <div class="college">College of Computer and Information Science</div>
</div>
"""

# (phrase, output term, combination key)
PHRASES = [
    ("nasakit ti ulo", "cephalalgia", "qPAIN+qHEAD"),
    ("nasakit ti ulok", "cephalalgia", "qPAIN+qHEAD"),
    ("sakit ti ulo", "cephalalgia", "qPAIN+qHEAD"),
    ("sakit ti ulok", "cephalalgia", "qPAIN+qHEAD"),
    ("agsakit ulo", "cephalalgia", "qPAIN+qHEAD"),
    ("agsakit ulok", "cephalalgia", "qPAIN+qHEAD"),
    ("agsakit ti ulo", "cephalalgia", "qPAIN+qHEAD"),
    ("nasakit buksit", "abdominal pain", "qPAIN+qABD"),
    ("nasakit ti buksit", "abdominal pain", "qPAIN+qABD"),
    ("nasakit nga buksit", "abdominal pain", "qPAIN+qABD"),
    ("sakit ti buksit", "abdominal pain", "qPAIN+qABD"),
    ("sakit buksit", "abdominal pain", "qPAIN+qABD"),
    ("agsakit buksit", "abdominal pain", "qPAIN+qABD"),
    ("agsakit ti buksit", "abdominal pain", "qPAIN+qABD"),
]

# (task, phase, start day of Nov, end day, duration in days)
CALENDAR = [
    ("Research and collection of materials", "Research", 2, 9, 8),
    ("Summarization of research", "Research", 7, 10, 4),
    ("Finding validators", "Research", 1, 7, 7),
    ("Consultation with validators & revisions", "Validation", 8, 13, 6),
    ("System design development", "Development", 14, 17, 4),
    ("Automaton development / simulation", "Development", 14, 18, 5),
    ("UI/UX development", "Development", 18, 23, 6),
    ("Backend and database development", "Development", 18, 23, 6),
    ("Integration and prototype draft", "Development", 24, 26, 3),
    ("Debugging, testing and user tests", "Testing", 27, 30, 4),
]

CONTRIBUTIONS = [
    ("James, Crystal Jane A.", 5, 5),
    ("Lozano, Mac Edison S.", 5, 5),
    ("Perdon, James Christian J.", 5, 5),
    ("Valeza, Reinwald Marone", 5, 5),
]

REFERENCES = [
    "Adoptante, A. J. M., Castro, J. A. D. v., Medrana, M. L. B., Ocampo, A. P. B., Peramo, E. C., &amp; Miranda, M. R. M. (2025). Benchmarking Open-Source Large Language Models on Code-Switched Tagalog-English Retrieval Augmented Generation. Journal of Advances in Information Technology, 16(2), 233-242. https://doi.org/10.12720/jait.16.2.233-242",
    "Andrew McCallum. (n.d.). Introduction to Natural Language Processing - CS 585.",
    "Barriers Readiness And Challenges Of Barangay Healthworkers (BHWS) In Utilizing Electronic Health Records Systems",
    "Baliola, M. Y. T., Golpe, M. R., &amp; Advincula-Lopez, L. V. (2024). Gains and challenges of the Barangay Health Worker (BHW) program during COVID-19 in selected cities in the Philippines. Journal of Health Research, 38(1). https://archium.ateneo.edu/dev-stud-faculty-pubs/133/",
    "Cajote, R. D., Cristina, R., Guevara, L., Gringo, M., Bayona, A. R., &amp; Lucas, R. G. (2024). Philippine Languages Database: A Multilingual Speech Corpora for Developing Systems for Philippine Spoken Languages.",
    "Cognetta, M., &amp; Okazaki, N. (2025). Tokenization as Finite-State Transduction. Computational Linguistics, 51(4), 1119-1149. https://doi.org/10.1162/coli.a.23",
    "Colorado Access. (2023, August 14). Language and healthcare access. https://www.coaccess.com/blog/language/",
    "de Mesa, R. Y. H., Galingana, C. L. T., Tan-Lim, C. S. C., Javelosa, M. A. U., Panganiban, J. M. S., Fabian, N. M. C., Calderon, Y., Rey, M. P., Bernal-Sundiang, N., Sanchez, J. T., Dans, L. F., Casile, R. U., &amp; Dans, A. L. (2024). Facing the digital frontier: exploring user acceptance of electronic health records in an urban, rural and remote setting in the Philippines. BMJ Open Quality, 13(2). https://doi.org/10.1136/bmjoq-2023-002621",
    "Dreisbach, C., Koleck, T. A., Bourne, P. E., &amp; Bakken, S. (2019). A systematic review of natural language processing and text mining of symptoms from electronic patient-authored text data. International Journal of Medical Informatics, 125, 37-46. https://doi.org/10.1016/j.ijmedinf.2019.02.008",
    "Fraser, H., Crossland, D., Bacher, I., Ranney, M., Madsen, T., &amp; Hilliard, R. (2023). Comparison of Diagnostic and Triage Accuracy of Ada Health and WebMD Symptom Checkers, ChatGPT, and Physicians for Patients in an Emergency Department: Clinical Data Analysis Study. JMIR mHealth and uHealth, 11(1). https://doi.org/10.2196/49995",
    "Herrera, M., Aich, A., &amp; Parde, N. (2022). TweetTaglish: A Dataset for Investigating Tagalog-English Code-Switching.",
    "Hopcroft, J. E., Motwani, Rajeev., &amp; Ullman, J. D. (2007). Introduction to automata theory, languages, and computation. Pearson/Addison Wesley.",
    "James Miranda, L. v. (2023). calamanCy: A Tagalog Natural Language Processing Toolkit. https://github.com/explosion/floret",
    "Joshi, P., Sikder, S. S., Mekuria, F. T., Mateo, A., &amp; Bayombong, M. T. (2025). Digital health for Barangay Health Workers: a mixed-methods baseline assessment in Quezon, Philippines. https://doi.org/10.21203/rs.3.rs-7216218/v1",
    "Koleck, T. A., Tatonetti, N. P., Bakken, S., Mitha, S., Henderson, M. M., George, M., Miaskowski, C., Smaldone, A., &amp; Topaz, M. (2021). Identifying symptom information in clinical notes using natural language processing. Nursing Research, 70(3), 173-183. https://doi.org/10.1097/NNR.0000000000000488",
    "Kopka, M., von Kalckreuth, N., &amp; Feufel, M. A. (2025). Accuracy of online symptom assessment applications, large language models, and laypeople for self-triage decisions. Npj Digital Medicine, 8(1). https://doi.org/10.1038/s41746-025-01566-6",
    "Mavmatrix, M., &amp; Qudah, F. (2019). PARSING CODE-SWITCHED TAGLISH LANGUAGE BY CREATING CONSTITUENTS. https://mavmatrix.uta.edu/cse_theses/370",
    "Meyer, A. N. D., Giardina, T. D., Spitzmueller, C., Shahid, U., Scott, T. M. T., &amp; Singh, H. (2020). Patient perspectives on the usefulness of an artificial intelligence-assisted symptom checker: Cross-sectional survey study. Journal of Medical Internet Research, 22(1). https://doi.org/10.2196/14679",
    "NowServing. (2025, June 13). Healthcare access for Filipinos in rural areas. https://nowserving.ph/blog/rural-healthcare-access-philippines/",
    "Philippine Statistics Authority. (2025). Every 10 Filipinos, 9 have basic literacy while 7 have functional literacy. https://psa.gov.ph/content/every-10-filipinos-9-have-basic-literacy-while-7-have-functional-literacy",
    "Postiglione, A. (2024). Finite State Automata on Multi-Word Units for Efficient Text-Mining. Mathematics, 12(4). https://doi.org/10.3390/math12040506",
    "Sagae, K., &amp; Lavie, A. (2006). A Best-First Probabilistic Shift-Reduce Parser. Association for Computational Linguistics.",
    "Salve, H. N., &amp; Tubil, P. N. T. (2025a). Bilingual Code-Switching Using XLM-RoBERTa. https://doi.org/10.36227/techrxiv.175756344.42614762/v1",
    "Salve, H. N., &amp; Tubil, P. N. T. (2025b). Tokenization Efficiency in Code-Switched Text: Comparing SentencePiece and Byte-Pair Encoding on Taglish. https://doi.org/10.36227/techrxiv.175756338.86755792/v1",
    "Steinkamp, J. M., Bala, W., Sharma, A., &amp; Kantrowitz, J. J. (2020). Task definition, annotated dataset, and supervised natural language processing models for symptom extraction from unstructured clinical notes. Journal of Biomedical Informatics, 102. https://doi.org/10.1016/j.jbi.2019.103354",
    "Villanueva, J. M. (2022). Eliminating language barriers in public health communication via Machine-Aided Translation (MAT) and sociolinguistic analysis. International Journal of Linguistics and Translation Studies, 3(1), 41-55. https://doi.org/10.36892/ijlts.v3i1.205",
    "Visperas, M., Borjal, C. J., Adoptante, J., Peramo, E., Abacial, D. S., &amp; Decano, M. M. (n.d.). iTANONG-DS: A Collection of Benchmark Datasets for Downstream Natural Language Processing Tasks on Select Philippine Languages. https://huggingface.co/dost-asti",
    "Wallace, W., Chan, C., Chidambaram, S., Hanna, L., Acharya, A., Daniels, E., Normahani, P., Matin, R. N., Markar, S. R., Sounderajah, V., Liu, X., &amp; Darzi, A. (2024). Evaluating the diagnostic and triage performance of digital and online symptom checkers for the presentation of myocardial infarction; A retrospective cross-sectional study. PLOS Digital Health, 3(8). https://doi.org/10.1371/journal.pdig.0000558",
]

PROJECT_REFERENCES = [
    "LingGaling App Design Guide, draft v0.1 (December 7, 2026). COSC 302, BSCS 3-5, PUP Sta. Mesa.",
    "LingGaling Design Bible, draft (December 2026).",
    "LingGaling Development Annotations, working document v1 (November 29, 2026).",
    "Constantino, E. Ilokano Dictionary. University of Hawaii Press.",
    "Rubino, C. (1997). A Reference Grammar of Ilocano. University of California, Santa Barbara.",
    "Department of Health. Revised Implementing Rules and Regulations of RA 11332 (2020); Administrative Order 2020-0013.",
]


def _source(relative):
    return (ROOT / relative).read_text(encoding="utf-8")


def _slice(text, start, end):
    i = text.find(start)
    if i < 0:
        return text
    j = text.find(end, i + len(start))
    return text[i:] if j < 0 else text[i:j]


def _phrase_classes(phrase, concepts, entries):
    classes = {}
    for entry in entries:
        classes[entry["surface_form"]] = concepts[entry["concept_id"]]["token_class"]
    return [classes.get(word, "?") for word in phrase.split()]


def _rule_path(classes):
    rules = [
        {"p": "R2", "f": "R3", "b": "R4", "s": "R5"}.get(cls, "R1") for cls in classes
    ]
    rules.append("R9")
    return " &rarr; ".join(rules)


def build_group_paper(concepts, entries, combos):
    phrase_rows = []
    for phrase, term, key in PHRASES:
        classes = _phrase_classes(phrase, concepts, entries)
        chips = " ".join(
            f"<span class='pill'>{e(word)} {e(cls)}</span>"
            for word, cls in zip(phrase.split(), classes)
        )
        phrase_rows.append(
            f"<tr><td>{e(phrase)}</td><td>{chips}</td>"
            f"<td class='small'>{_rule_path(classes)}</td>"
            f"<td>{e(term)} <span class='muted small'>[{e(key)}]</span></td></tr>"
        )

    gantt_rows = []
    for task, phase, start, end, duration in CALENDAR:
        left = (start - 1) / 30 * 100
        width = duration / 30 * 100
        gantt_rows.append(
            f'<div class="g-row"><span class="g-label">{e(task)}</span>'
            f'<span class="g-track"><span class="g-bar g-{phase.lower()}" '
            f'style="left:{left:.1f}%;width:{width:.1f}%"></span></span></div>'
        )
    calendar_rows = "".join(
        f"<tr><td>{e(task)}</td><td>{e(phase)}</td><td>Nov {start}</td>"
        f"<td>Nov {end}</td><td>{duration} days</td></tr>"
        for task, phase, start, end, duration in CALENDAR
    )
    contribution_rows = "".join(
        f"<tr><td>{e(name)}</td><td class='c'>{doc}</td><td class='c'>{prog}</td></tr>"
        for name, doc, prog in CONTRIBUTIONS
    )
    reference_items = "".join(f"<p>{ref}</p>" for ref in REFERENCES)
    project_reference_items = "".join(f"<p>{ref}</p>" for ref in PROJECT_REFERENCES)

    normalizer = _source("engine/lib/models/normalizer.dart")
    dfa = _source("engine/lib/models/moore_dfa.dart")
    pda = _source("engine/lib/models/pda.dart")
    pda_excerpt = _slice(
        pda,
        "  (List<ParsedClause> clauses, String? reason) parse(",
        "  static bool _isModifier",
    )
    resolver = _source("engine/lib/models/resolver.dart")
    resolver_excerpt = _slice(
        resolver,
        "  TranslationResult resolve(",
        "  CombinationRow? _findRow",
    )

    return f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<title>LingGaling - Group 5 Project Documentation</title><style>{CSS}{GROUP_CSS}</style></head>
<body>

<section class="title-page">
  <div class="seal">&#9733;</div>
  <div class="univ">POLYTECHNIC UNIVERSITY OF THE PHILIPPINES</div>
  <div class="paper-title">LingGaling: A Moore DFA and Pushdown Automaton Framework for
  Translating Ilocano Symptom Terms into Standardized Medical Terminology</div>
  <p>Presented to the<br>Faculty of the College of Computer and Information Science<br>
  <b>POLYTECHNIC UNIVERSITY OF THE PHILIPPINES - Sta. Mesa</b><br>A.Y. 2026-2027</p>
  <p>In partial fulfillment of the course<br><b>COSC 302 - Automata and Language Theory</b></p>
  <p>Presented by:</p>
  <p class="members"><b>GROUP 5</b><br><br>
  James, Crystal Jane A.<br>
  Lozano, Mac Edison S.<br>
  Perdon, James Christian J.<br>
  Valeza, Reinwald Marone</p>
  <p><b>BSCS 3-5</b></p>
  <p><b>Prof. Ria A. Sagum</b><br>Instructor</p>
  <p>December 09, 2026</p>
</section>

{PUP_HEAD}
<h2>I. System Architecture (Automaton)</h2>
<p>LingGaling is a five-stage pipeline: <b>Normalizer</b>, <b>Tokenizer</b>,
<b>Moore DFA</b>, <b>Pushdown Automaton</b> and <b>Resolver</b>. The DFA reads one
word at a time and emits a <code>(class, term)</code> token; the PDA reads those
token classes and uses a stack to hold pending modifiers and predicates until the
body part or symptom arrives; the Resolver maps each accepted clause through the
combination table.</p>
<h3>Word level: Moore DFA</h3>
{DFA_SVG}
<h3>Phrase level: pushdown automaton</h3>
{PDA_SVG}
<p>Classes: <b>b</b> body part, <b>p</b> predicate, <b>s</b> self-contained
symptom, <b>mn</b> negation, <b>ms</b> severe, <b>ml</b> mild, <b>f</b> function
word, <b>c</b> "and", <b>x</b> "but". Ilocano is predicate-first, so modifiers and
predicates are stacked before the body part; the stack also ends negation at a
clause boundary.</p>

<h3>Accepted symptom phrases</h3>
<p>These phrases are covered by the current automaton. Each is a predicate
(<code>sakit</code>, <code>nasakit</code>, <code>agsakit</code>), an optional
function word or ligature (<code>ti</code>, <code>nga</code>), and a body part
(<code>ulo</code>, <code>ulok</code>, <code>buksit</code>).</p>
<table>
  <tr><th style="width:120pt">Phrase</th><th style="width:150pt">Token classes</th>
      <th style="width:80pt">PDA rules</th><th>Result</th></tr>
  {''.join(phrase_rows)}
</table>

<h2>II. Pseudocode</h2>
<pre class="code">ALGORITHM Translate(raw, L)
INPUT:  raw Ilocano text; L = lexicon (surface forms, concepts, combinations)
OUTPUT: TranslationResult(status, reason, failedWord, clauses)

  words  &larr; Normalize(raw, L)       // lower-case, strip punctuation, merge
                                      // multi-word entries, move "unay"
  if words = empty then return NOT_RECOGNIZED(EMPTY_INPUT)

  tokens, ignored &larr; DfaRun(words) // Moore DFA: one (class, term) per word;
                                      // unknown words are skipped and listed
  if tokens = empty then return NOT_RECOGNIZED(UNKNOWN_WORD, ignored)

  clauses, reason &larr; PdaParse(tokens)
  // stack machine, rules R1-R9:
  //   R1/R2 push modifier/predicate, R3 skip function word,
  //   R4 pop predicate + compose, R5 record symptom, R6 attach modifier,
  //   R7/R8 new clause on "and"/"but", R9 accept with an empty stack
  if reason != null then return NOT_RECOGNIZED(reason) + recognized words

  return Resolve(clauses, L)          // combination lookup; attach negation (mn)
                                      // and severity (ms/ml)
                                      // NO_COMBINATION / BLOCKED_IDIOM / TERM_PENDING
</pre>

<h2>III. Image Documentation</h2>
<p>The interface is built from the LingGaling Design Bible: a gradient header, a
serif input card, pill controls, and result cards with status icons and chips.</p>
<img class="shot" src="assets/screen_main.jpg" alt="Main screen">
<p class="caption">Main screen: Ilocano input, Translate, and the Result / How it works switch.</p>
<img class="shot" src="assets/screen_translated.jpg" alt="Translated result">
<p class="caption">Accepted result: fever (negated, exact) and cephalalgia (severe, synonym).</p>
<img class="shot" src="assets/screen_how_technical.jpg" alt="Technical trace">
<p class="caption">Automaton tracking mode: the PDA trace with token, rule, state and stack.</p>

<h2>IV. Code Implementation Documentation</h2>
<h3>4.1 App Interface Screenshot</h3>
<img class="shot" src="assets/screen_not_recognized.jpg" alt="Not recognized">
<p class="caption">Failure path: the structure is invalid, but the recognized words
and the ignored words are still reported.</p>

<h3>4.2 Code Snippet</h3>
<p><b>Normalizer</b> (<code>engine/lib/models/normalizer.dart</code>)</p>
<pre class="code">{e(normalizer)}</pre>
<p><b>Moore DFA</b> (<code>engine/lib/models/moore_dfa.dart</code>)</p>
<pre class="code">{e(dfa)}</pre>
<p><b>PDA parse loop</b> (<code>engine/lib/models/pda.dart</code>, excerpt)</p>
<pre class="code">{e(pda_excerpt)}</pre>
<p><b>Resolver</b> (<code>engine/lib/models/resolver.dart</code>, excerpt)</p>
<pre class="code">{e(resolver_excerpt)}</pre>

<h3>4.3 Descriptive Breakdown</h3>
<ul>
  <li><b>Normalizer.</b> Lower-cases the input, removes punctuation, replaces a
  slash with <code>ken</code>, collapses spaces, merges multi-word lexicon
  entries by longest match, and moves <code>unay</code> before the word it
  modifies so the PDA sees modifiers first.</li>
  <li><b>Moore DFA.</b> All states share the same transitions, so the DFA is a
  dictionary from a normalized word to <code>(state, class, term)</code>. Words
  outside the lexicon reach <code>q&perp;</code>; the app skips and lists them
  instead of rejecting the sentence.</li>
  <li><b>PDA.</b> A stack holds pending modifiers and predicates. A body part
  pops the predicate (R4); a symptom is recorded by itself (R5); modifiers are
  attached after the clause core (R6); "and"/"but" start a new clause only when
  the stack is clear (R7/R8); R9 accepts only at the end with an empty stack.
  Negation therefore ends at the clause boundary.</li>
  <li><b>Resolver.</b> The clause key is <code>predicate+body</code> (e.g.
  <code>qPAIN+qHEAD</code>) or a symptom concept (e.g. <code>qFEVER</code>). A
  missing row is <code>NO_COMBINATION</code>, a blocked row
  <code>BLOCKED_IDIOM</code>, and an unconfirmed term <code>TERM_PENDING</code>.
  Negation and severity are attached to the resolved clause.</li>
</ul>

<h2>V. Calendar of Activities</h2>
<div class="gantt">
  {''.join(gantt_rows)}
  <div class="g-axis"><span>Nov 01</span><span>Nov 06</span><span>Nov 11</span><span>Nov 16</span><span>Nov 21</span><span>Nov 26</span><span>Nov 30</span></div>
</div>
<div class="legend">
  <span><i class="g-research"></i>Research</span>
  <span><i class="g-validation"></i>Validation</span>
  <span><i class="g-development"></i>Development</span>
  <span><i class="g-testing"></i>Testing</span>
</div>
<table>
  <tr><th>Task</th><th>Phase</th><th>Start</th><th>End</th><th>Duration</th></tr>
  {calendar_rows}
</table>

<h2>VI. Contribution Matrix</h2>
<p>The following table outlines the individual contributions of each team member
for the Documentation and Programming phases of the project. Members are
evaluated on a standardized 0 to 5 scoring system: 5 exceeds expectations,
4 consistent and correct contributions, 3 baseline, 2 needs work, 1 needs major
revisions, 0 no contributions.</p>
<table>
  <tr><th>NAME</th><th style="width:110pt">DOCUMENTATION</th><th style="width:110pt">PROGRAMMING</th></tr>
  {contribution_rows}
</table>

<h2>References</h2>
<div class="refs">
{reference_items}
</div>
<h3>Project sources</h3>
<div class="refs">
{project_reference_items}
</div>

</body></html>
"""


def main():
    concepts, entries, combos = load_seed()
    DOCS.mkdir(exist_ok=True)
    (DOCS / "LingGaling-Group5-Project-Documentation.html").write_text(
        build_group_paper(concepts, entries, combos), encoding="utf-8"
    )
    print("Wrote docs/LingGaling-Group5-Project-Documentation.html")


if __name__ == "__main__":
    main()
