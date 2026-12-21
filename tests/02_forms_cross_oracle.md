# Round 2 Results: Morphology & Reverse-Reader Cross-Oracle (`rupa.hny`, `vcheck.hny`, `sounds.hny`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/02_forms_cross_oracle.pred.md`
SHA-256: `cf634be061e41e146db1a216619bb7684780c5671ef9a00b09d6c38874a234a5`
Logs: `fuzz/out/r2_verbs_targeted.log`, `fuzz/out/r2_verbs_vcheck.log`, `fuzz/out/r2_sounds_morph.log`, `fuzz/out/r2_unbuilt.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| P2.1 Imperative 1sg natva gap (`karavāṇi`, `smarāṇi`) | **CONFIRMED** | `mform(kṛ,8,2,0,6) = "karavāṇi"` → `vreal = 0`; `mform(smṛ,1,2,0,6) = "smarāṇi"` → `vreal = 0` (`r2_verbs_targeted.log`, 4.26 s) |
| P2.2 `paricaya` misses `सन्ति`, `एति`, `यन्ति` | **CONFIRMED** | `paricaya("सन्ति") = "readings 0\n"` (`vreal = 2`), `paricaya("एति") = "readings 0\n"` (`vreal = 3`), `paricaya("यन्ति") = "readings 0\n"` (`vreal = 6`) |
| P2.3 `vreal(fromiast("dāyate")) == 0` | **FAILED PREDICTION** (honestly reported) | `vreal(fromiast("dāyate")) = 2` and `paricaya("दायते")` returned both `dai` (bhvādi) and `dā` (adādi) |
| P2.4 `vreal(āsīt) == 0` and `vreal(edhi) == 0` | **CONFIRMED** | `mform(as,2,3,0,0) = "āsīt"` → `vreal = 0`; `mform(as,2,2,0,3) = "edhi"` → `vreal = 0` |
| P2.5 60-root Dhātupāṭha fuzz vs `vreal` | **CONFIRMED (+ UNEXPECTED CAUSATIVE BUG FOUND)** | 60/60 built roots (`r2_verbs_vcheck.log`, 84.9 s): present **60/60**, passive **60/60**, optative **60/60**, causative **59/60** (fail: `j=1057` `srai` → `"srāpayati"`), imp 1sg **49/60** (11 fails, first `j=1379` `pluṣ` → `"pluṣyāṇi"`), imperfect **59/60** (fail: `j=2166` `ūna` → `"aunayat"`) |
| P2.6 Stack A exhaustive `whatis` round-trip | **CONFIRMED** | **192/192** noun forms and **126/126** verb forms passed identically in Devanagari & IAST (`r2_sounds_morph.log`, 60.7 s) |
| P2.7 Silence with reason (out-of-lexicon & unbuilt class 3) | **CONFIRMED** | `whatis("gajaḥ") = ""` (no reason); for `nij` (`j=1243`, class 3, `built=0`), `rupani("निज्")` prints `(एतस्य गणस्य रूपाणि न निर्मितानि)`, while `pform(nij,3,0,0)` silently fabricates ungrammatical `"ninejti"` (`r2_unbuilt.log`) |
| P2.8 17 Dec 2026 fixes regression | **CONFIRMED** | `akaroḥ`, `dāpayati`, `dāyate` (both `dā` cl.2 and `dai` cl.1) all match |

## Reduced Findings

### F2.1 — `paricaya` Returns `readings 0` on Grammar-Built Present Forms (`सन्ति`, `एति`, `यन्ति`)
```
-- the smallest case (one word)
ask bytes(todeva(pform(fromiast("as"), 2, 0, 2)))
ask bytes(paricaya("सन्ति"))
ask vreal(fromdeva("सन्ति"))
-- expected: paricaya("सन्ति") includes root अस् (अदादिः, परस्मैपदम्, प्रथमपुरुषः, बहुवचनम्) (record: rupa.hny:526 pform, 6.4.111 śnasor allopaḥ; vreal returns 2)
-- seen: pform builds "सन्ति", vreal returns 2, paricaya("सन्ति") returns "readings 0\n" (same for "एति" [vreal 3, paricaya 0] and "यन्ति" [vreal 6, paricaya 0]) (ran: fuzz.sh run r2_verbs_targeted)
-- verdict: a fault of the grammar (rupa.hny:822 fs(s0, r0) omits s←a for 6.4.111 and e/y←i, o/v←u, a←ṛ for initial-vowel guṇa/yaṇ)
```

### F2.2 — `vreal` Returns `0` for ALL Imperative 1sg Forms Undergoing 8.4.1–2 Natva (`karavāṇi`, `smarāṇi`, `pluṣyāṇi`)
```
-- the smallest case (one word)
ask bytes(toiast(mform(fromiast("kṛ"), 8, 2, 0, 6)))
ask vreal(mform(fromiast("kṛ"), 8, 2, 0, 6))
-- expected: vreal >= 1 (record: RULE.md cites mform(kṛ,8,2,0,6) = karavāṇi; Pāṇini 8.4.1-2 raṣābhyāṃ no ṇaḥ samānapade; rupa.hny:808 mform applies nni)
-- seen: mform builds "karavāṇi", vreal returns 0; 11/60 (18.3%) seeded roots failed imp 1sg (e.g. pluṣ → "pluṣyāṇi", smṛ → "smarāṇi") (ran: fuzz.sh run r2_verbs_targeted, r2_verbs_vcheck)
-- verdict: a fault of the grammar (vcheck.hny:31-32 TT and TX only match dental "āni", never retroflex "āṇi")
```

### F2.3 — `vreal` Returns `0` for Imperfect of Long-Vowel-Initial Roots (`ūna` → `aunayat`) and `as` (`āsīt`, `edhi`)
```
-- the smallest case (one word)
ask bytes(toiast(mform(fromiast("ūna"), 10, 3, 0, 0)))
ask vreal(mform(fromiast("ūna"), 10, 3, 0, 0))
ask vreal(mform(fromiast("as"), 2, 3, 0, 0))
ask vreal(mform(fromiast("as"), 2, 2, 0, 3))
-- expected: vreal >= 1 for grammar-built imperfect and imperative forms (record: 6.1.90 āṭaś ca; 7.3.96 astisico 'pṛkte; 6.4.119 ghu-mā-sthā... edhi; rupa.hny:808)
-- seen: mform builds "aunayat", "āsīt", "edhi", all three return vreal = 0 (ran: fuzz.sh run r2_verbs_vcheck, r2_verbs_targeted)
-- verdict: a fault of the grammar (vcheck.hny:43 unaug maps au→u only, never ū, and ai→i only, never ī; TX lacks "īt"; SXT lacks suppletive imperative stem "e" for as)
```

### F2.4 — `vreal` Returns `0` for Causative of `ai`-Root `srai` (`srāpayati`)
```
-- the smallest case (one word)
ask bytes(toiast(cform(fromiast("srai"), 1, 0, 0)))
ask vreal(cform(fromiast("srai"), 1, 0, 0))
-- expected: vreal >= 1 (record: RULE.md 17 Dec 2026 fix "the causative of e ai o roots"; Pāṇini 6.1.45 + 7.3.36 arti-hrī-vlī... puk; rupa.hny:705)
-- seen: cform builds "srāpayati", vreal returns 0 (ran: fuzz.sh run r2_verbs_vcheck, Dhātupāṭha record 1057)
-- verdict: a fault of the grammar (vcheck.hny:21 pre-built stem index SXT is stale or dropped srāpay for srai)
```

### F2.5 — `pform` Silently Fabricates Ungrammatical Forms When `built(r, g) == 0` (`nij` → `"ninejti"`)
```
-- the smallest case (one word)
ask built(fromiast("nij"), 3)
ask bytes(toiast(pform(fromiast("nij"), 3, 0, 0)))
-- expected: silence with reason (as rupani("निज्") prints "(एतस्य गणस्य रूपाणि न निर्मितानि)") (record: rupa.hny:524 built, 541 e2; Pāṇini 7.4.75 + 8.2.30 gives nenekti)
-- seen: built = 0, yet pform(fromiast("nij"), 3, 0, 0) silently outputs ungrammatical "ninejti" (and speak.hny's vkvak calls pform without checking built) (ran: fuzz.sh run r2_unbuilt)
-- verdict: a fault of the grammar (pform/mform should guard on built(r, g) or callers like vkvak must check built before emitting forms)
```

### F2.6 — `whatis` Returns Bare `""` Without Reason on Out-of-Lexicon Words
```
-- the smallest case (one word)
ask bytes(whatis("gajaḥ"))
-- expected: silence with a stated reason (e.g. "not in lexicon", like scene.hny scword's "not in this vocabulary") (record: TRANSLATOR_PROMPT Property 6 "Silence has a reason")
-- seen: "" (length 0) (ran: fuzz.sh run r2_sounds_morph)
-- verdict: not defined in the record / a Choice for the founder (whether empty string "" is the machine-level silent return or whether user-facing whatis should state a reason)
```

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No — pure Honey V1 cross-oracle against the grammar's own builders and readers.
2. Built before reading: Checked — read `rupa.hny`, `vcheck.hny`, `sounds.hny`, `RULE.md` first.
3. Beside, not in: Checked — tests `honeymcp/post/` libraries directly (read-only).
4. Counting promoted to decided: No — counts reported as tallies; every failure reduced to exact minimal case.
5. Wrong standing word: Checked — distinguished `decided 0` from `a wall` and `a Choice`.
6. Wrong unit: Checked — generated directly from Dhātupāṭha records (`0..ND-1`) and lexicon sounds, zero LLM-recalled Sanskrit.
7. Tool not measured: Checked — timed all runs (`1.37 s`, `4.26 s`, `60.7 s`, `84.9 s`).
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No.
10. Wrong yardstick: No.
11. Unfaithful record: Checked — P2.3 (`dāyate`) explicitly reported as FAILED PREDICTION; pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
