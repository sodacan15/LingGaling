-- Combination rows (design guide section 10.2).
-- A row is keyed by predicate + body part, or by one self-contained symptom.
-- mapping_type is exact / synonym / broader. TODO [O]: the group can still
-- change any of these labels; rows with no confirmed term stay NULL.

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qFEVER', 'term', 'fever', 'exact', 'Proposal');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qCOUGH', 'term', 'cough', 'exact', 'Proposal Table 1');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qCOLD', 'term', 'runny nose', 'synonym', 'Verifier gloss: runny nose / colds');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qCHILL', 'term', 'chills', 'exact', 'Design notes: chills');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qRASH', 'term', 'rash', 'exact', 'Design notes: rash');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qPAIN', 'qHEAD', NULL, 'term', 'cephalalgia', 'synonym', 'Proposal worked example; cephalalgia = headache');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qPAIN', 'qABD', NULL, 'term', 'abdominal pain', 'exact', 'Verifiers: sakit ti buksit / sakit ti tian (stomach ache)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qPAIN', 'qBODY', NULL, 'term', NULL, NULL, 'Verifier rule: sakit + body part = pain');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qHOT', 'qBODY', NULL, 'term', 'fever', 'synonym', 'Verifier rule: napudot + bagi = fever');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qHOT', 'qHEAD', NULL, 'blocked', NULL, NULL, 'Idiom napudot ti ulo (hot-tempered) excluded by the verifiers');

-- Added from the annotated working document (v1, Nov 29 2026), section 4.3.
-- Terms are the verifiers' English glosses.

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qVOMIT', 'term', 'vomiting', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qDIARRHEA', 'term', 'diarrhea', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qWEAKNESS', 'term', 'weakness', 'synonym', 'Verifier gloss: weakening (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qFATIGUE', 'term', 'fatigue', 'broader', 'Verifier gloss: fatigue for "easy fatigability" (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qBLEEDGUMS', 'term', 'bleeding gums', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qNOSEBLEED', 'term', 'nose bleeding', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qDRYCOUGH', 'term', 'dry cough', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qJAUNDICE', 'term', 'jaundice', 'exact', 'Verifier gloss (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qREDEYE', 'term', 'eye redness', 'synonym', 'Verifier gloss: redness of eyes (annotated doc 4.3)');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qPAIN', 'qJOINT', NULL, 'term', 'arthralgia', 'synonym', 'Candidate from annotated doc section 7; arthralgia = joint pain');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES ('qPAIN', 'qMUSCLE', NULL, 'term', 'myalgia', 'synonym', 'Candidate from annotated doc section 7; myalgia = muscle pain');

INSERT INTO combination (predicate_concept, body_concept, symptom_concept, status, term, mapping_type, note)
VALUES (NULL, NULL, 'qDYSPNEA', 'term', 'difficulty breathing', 'exact', 'Verifier gloss (annotated doc 4.2)');

-- No row exists for qHOT + qABD [O].
