-- Lexicon entries (design guide section 8.3): one row per surface form.
-- Surface forms are normalized (lowercase). Multi-word forms keep one space.
-- TODO [O]: filipino_gloss, source_ref and verified_by are not given in the
-- guide's seed table, so they stay NULL instead of being invented.

-- qHEAD - head
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ulo', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ulok', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uloko', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ulom', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ulona', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uloda', 'qHEAD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ulomo', 'qHEAD');

-- qABD - abdomen
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('buksit', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('buksitko', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('buksitna', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('buksitda', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('tian', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('tiak', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('tiam', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('tiana', 'qABD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('tianda', 'qABD');

-- qBODY - body
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagi', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagik', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagiko', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagim', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagina', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagida', 'qBODY');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bagbagi', 'qBODY');

-- qPAIN - pain
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('sakit', 'qPAIN');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nasakit', 'qPAIN');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nasaksakit', 'qPAIN');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('agsakit', 'qPAIN');
-- Synonym forms listed in the annotated document's section 5.2.
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('masakit', 'qPAIN');

-- qHOT - elevated temperature
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('napudot', 'qHOT');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nagpudot', 'qHOT');

-- qFEVER - fever / pyrexia
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('gurigor', 'qFEVER');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('aggurigor', 'qFEVER');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('naggurigor', 'qFEVER');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('gurigorko', 'qFEVER');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('gurigorna', 'qFEVER');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('gurigorda', 'qFEVER');

-- qCOUGH - cough (ubbo is dropped)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uyek', 'qCOUGH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('aguyek', 'qCOUGH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagguyek', 'qCOUGH');
-- Possessive enclitics, following the same pattern as ulok / gurigorko /
-- buksitko. TODO [O]: these are analogical forms, not yet in the verifier table.
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uyekko', 'qCOUGH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uyekmo', 'qCOUGH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uyekna', 'qCOUGH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('uyekda', 'qCOUGH');

-- qNEG - negation
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('awan', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('awanen', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('awan pay', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saan', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saanak', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saanda', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('haan', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('diak', 'qNEG');
-- Synonym forms listed in the annotated document's section 5.2 (D6).
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saanen', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('dida', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('dikayo', 'qNEG');
-- Unverified spellings listed in the design annotations (section 14 of the
-- first guide / verifier table). TODO [O]: confirm with the native verifiers.
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('haanen', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saannen', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('diakon', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('saanpay', 'qNEG');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('haanpay', 'qNEG');

-- qSEV - severe
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nakaro', 'qSEV');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nakakaro', 'qSEV');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('unay', 'qSEV');
-- Verifier 2: "nadagsen = mabigat"; the group maps it to SEV.
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nadagsen', 'qSEV');

-- qMILD - mild (nalaka was added by Verifier 1 only; kept out [O])
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bassit', 'qMILD');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('bassit laeng', 'qMILD');
-- Verified by Verifier 2 in the annotated document's verification log.
-- Ambiguous: nalaka also means "easy".
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nalaka', 'qMILD');

-- qFUNC - function words (ignored)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ti', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('a', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nga', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('iti', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ni', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('dagiti', 'qFUNC');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('diay', 'qFUNC');

-- qAND - and
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ken', 'qAND');

-- qBUT - but
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ngem', 'qBUT');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nupay kasta', 'qBUT');

-- qCONJ - because (class [O], default x)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ngamin', 'qCONJ');

-- qCOLD - runny nose / nasal mucus (proposed; class [D])
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panateng', 'qCOLD');

-- qCHILL - chills (proposed; class [D])
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panaglamiis', 'qCHILL');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nalamiis', 'qCHILL');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('naglamiis', 'qCHILL');
-- Spelling variant listed by the verifiers (annotated doc 4.1).
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nagliamis', 'qCHILL');
-- Spelling used in source C2 (annotated doc 5.5).
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagliamis', 'qCHILL');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('ginaw', 'qCHILL');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('agtigerger', 'qCHILL');

-- qRASH - rash (proposed; class [D])
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagpantal', 'qRASH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('pantal', 'qRASH');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nagpantal', 'qRASH');

-- ---------------------------------------------------------------------------
-- Added from the annotated working document (v1, Nov 29 2026), section 4.3.
-- The glosses in that document come from the verifiers; they are not a
-- native-speaker review of the final output vocabulary.
-- ---------------------------------------------------------------------------

-- qVOMIT - vomiting
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagsarwa', 'qVOMIT');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagbakwar', 'qVOMIT');
-- Cross-checked synonyms: agsarua (JBLM Ilocano course), panagsarua
-- (Ilocano Wikipedia "Panagsarua").
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('agsarua', 'qVOMIT');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagsarua', 'qVOMIT');

-- qDIARRHEA - diarrhea (takki is attested as loose bowel movement)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagtakki', 'qDIARRHEA');
-- Constantino dictionary: TAKKI, BURIS; "agburis" = to have diarrhea.
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('agburis', 'qDIARRHEA');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('buris', 'qDIARRHEA');

-- qWEAKNESS - weakness
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagkakapsut', 'qWEAKNESS');
-- Cross-checked with the JBLM Ilocano course (agkapsot = to feel weak,
-- kapsot = weakness).
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('agkapsot', 'qWEAKNESS');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('kapsot', 'qWEAKNESS');

-- qDYSPNEA - difficulty breathing (annotated doc 4.2: verifier glosses)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('narigat a panaganges', 'qDYSPNEA');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nairut a panaganges', 'qDYSPNEA');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('marigatan nga aganges', 'qDYSPNEA');

-- qFATIGUE - fatigue
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nalaka a pannakabannog', 'qFATIGUE');

-- qBLEEDGUMS - bleeding gums
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagdara ti gugot', 'qBLEEDGUMS');

-- qNOSEBLEED - nose bleeding
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagdaringungo', 'qNOSEBLEED');

-- qJOINT - joints
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nagsusuupan', 'qJOINT');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('susuop', 'qJOINT');

-- qMUSCLE - muscle (piskel is the Ilocano form; masel is the borrowed form)
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('piskel', 'qMUSCLE');
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('masel', 'qMUSCLE');

-- qDRYCOUGH - dry cough
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('namaga nga uyek', 'qDRYCOUGH');

-- qJAUNDICE - jaundice
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('panagduyaw ti mata ken kudil', 'qJAUNDICE');

-- qREDEYE - eye redness
INSERT INTO lexicon_entry (surface_form, concept_id) VALUES ('nalabaga a mata', 'qREDEYE');

-- Rejected or unconfirmed by the verifiers, kept out on purpose:
--   ubbo (Tagalog loan; uyek only), sipug/angid, nalalo (unconfirmed),
--   wenno (OR, not AND), kamoras/kamuras, trangkaso, tuko/sarut/angkit.
-- TODO [O]: nangato ("high", e.g. nangato nga gurigor) still has no class.
