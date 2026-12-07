-- LingGaling database schema (design guide section 6.1).
-- This folder is the single source of truth for the data.

CREATE TABLE concept (
    concept_id  TEXT PRIMARY KEY,          -- e.g. qHEAD
    token_class TEXT NOT NULL CHECK (token_class IN ('b','p','s','mn','ms','ml','f','c','x')),
    term        TEXT NOT NULL             -- DFA output term or gloss
);

CREATE TABLE lexicon_entry (
    entry_id       INTEGER PRIMARY KEY,
    surface_form   TEXT NOT NULL UNIQUE,   -- normalized; may contain a space (awan pay)
    concept_id     TEXT NOT NULL REFERENCES concept(concept_id),
    filipino_gloss TEXT,
    source_ref     TEXT,
    verified_by    TEXT                   -- e.g. V1,V2
);

CREATE TABLE combination (
    combo_id          INTEGER PRIMARY KEY,
    predicate_concept TEXT REFERENCES concept(concept_id),
    body_concept      TEXT REFERENCES concept(concept_id),
    symptom_concept   TEXT REFERENCES concept(concept_id),
    status            TEXT NOT NULL CHECK (status IN ('term','blocked')),
    term              TEXT,              -- NULL until the group confirms it
    mapping_type      TEXT CHECK (mapping_type IN ('exact','synonym','broader')),
    note              TEXT,
    CHECK ((predicate_concept IS NOT NULL AND body_concept IS NOT NULL AND symptom_concept IS NULL)
        OR (predicate_concept IS NULL AND body_concept IS NULL AND symptom_concept IS NOT NULL))
);
