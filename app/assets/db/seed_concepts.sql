-- Concept rows (design guide section 8.3).
-- One row per DFA concept state.

INSERT INTO concept (concept_id, token_class, term) VALUES ('qHEAD',  'b',  'head');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qABD',   'b',  'abdomen');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qBODY',  'b',  'body');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qPAIN',  'p',  'pain');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qHOT',   'p',  'elevated temperature');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qFEVER', 's',  'fever / pyrexia');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qCOUGH', 's',  'cough');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qNEG',   'mn', 'negation');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qSEV',   'ms', 'severe');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qMILD',  'ml', 'mild');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qFUNC',  'f',  '(ignored)');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qAND',   'c',  'and');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qBUT',   'x',  'but');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qCONJ',  'x',  'because');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qCOLD',  's',  'runny nose / nasal mucus');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qCHILL', 's',  'chills');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qRASH',  's',  'rash');

-- Added from the annotated working document (v1, Nov 29 2026), section 4.3:
-- verifier glosses for words seen in the sources.
INSERT INTO concept (concept_id, token_class, term) VALUES ('qVOMIT',    's', 'vomiting');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qDIARRHEA', 's', 'diarrhea');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qWEAKNESS', 's', 'weakness');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qFATIGUE',  's', 'fatigue');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qBLEEDGUMS','s', 'bleeding gums');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qNOSEBLEED','s', 'nose bleeding');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qJOINT',    'b', 'joints');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qMUSCLE',   'b', 'muscle');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qDRYCOUGH', 's', 'dry cough');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qJAUNDICE', 's', 'jaundice');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qREDEYE',   's', 'eye redness');
INSERT INTO concept (concept_id, token_class, term) VALUES ('qDYSPNEA',  's', 'difficulty breathing');
