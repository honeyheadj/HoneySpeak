# Round 19 Pre-Run Predictions: `kṛtya` Gerundives (`tavya`/`anīyar`/`yat`/`ṇyat`/`kyap`) & Consonant-Stem Noun Declensions (`-an`, `-vat`/`-mat`/`-at`, `-t`/`-d`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`nn`, `masc`, `neut2`, `fem`, `natva`, `ENDMR`, `ENDS`)
- `src/unified/rupa_engine.hny` (`lut_it`, `lut_an`, `lut_set`, `lut_r0`, `gr`, `cbv`, `ln_vr`, `mit`, `nnt`, `cstem`)
- `src/speak.hny` (`VKK`, `vsk`, `vck`, `vkkf`, `vknoun`, `vkvak`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: expand `nn(s, k, g)` from 11 → **16 gender×stem classes** by adding consonant-stem declensions (full 24 case×number forms each):
  - Masc `-an` (`rājan` syncopated `6.4.134` + `8.4.40` `rājñā`, `ātman` non-syncopated `6.4.137`, `brahman` with `8.4.2` `natva` & `8.4.37` `brahman`, `8.2.7` `nalopaḥ`);
  - Neut `-an` (`karman` with `natva` `karma/karmaṇī/karmāṇi`, `nāman` syncopated `nāma/nāmnī/nāmāni/nāmnā`);
  - Masc & Neut `-vat`/`-mat`/`-at` (`bhagavat`, `dhanavat`, `buddhimat`, `bhavat`, `jagat`, with `6.4.14` `-vān`/`-mān`, `8.2.39` `-dbhyām`/`-dbhiḥ`, `8.4.55` `-tsu`);
  - Masc `-t`/`-d` (`marut`, `suhṛd`, with `8.4.56` `suhṛt`, `8.2.39` `marudbhiḥ`, `8.4.55` `suhṛtsu`).
- `src/unified/rupa_engine.hny`: add `kṛtya` gerundives (`3.1.95`):
  - `tavya(r, g)` & `tavya_caus(r, g)` (`3.1.96`, reusing `lut_it` + `cjoin`);
  - `aniyar(r, g)` & `aniyar_caus(r, g)` (`3.1.96` with `8.4.2` `natva`);
  - `krtya_y(r, g)` (`3.1.97` `aco yat` + `6.4.65` `deya/peya/jñeya` + `6.1.79` `bhavya/śravya`, `3.1.98` `labhya/śakya`, `3.1.109` `kyap` `stutya/śiṣya/itya/vṛtya`, `3.1.124` `ṇyat` `kārya/hārya/vācya/tyājya/pāṭhya/grāhya/bhedya/bodhya/lekhya`).
- `src/speak.hny`: expand `VKK` from 6 → 9 specifiers (`+तव्य, अनीयर्, यत्`) with full Devanagari/IAST parity and consonant-stem declensions live in `vkvak`.

## 3. Predictions (committed before implementing or running)
- **P19.1 (`kṛtya` gerundives — 58/58 forms):**
  - `tavya` (18): `bhavitavya`, `paṭhitavya`, `edhitavya`, `corayitavya`, `bhāvayitavya`, `grahītavya`, `netavya`, `kartavya`, `śrotavya`, `jetavya`, `dātavya`, `sthātavya`, `vaktavya`, `boddhavya`, `dagdhavya`, `labdhavya`, `draṣṭavya`, `gantavya`.
  - `anīyar` (16): `bhavanīya`, `karaṇīya`, `haraṇīya`, `smaraṇīya`, `śravaṇīya`, `nayanīya`, `jayanīya`, `dānīya`, `pānīya`, `darśanīya`, `paṭhanīya`, `gamanīya`, `vacanīya`, `rakṣaṇīya`, `grahaṇīya`, `coraṇīya`.
  - `yat`/`ṇyat`/`kyap` (24): `deya`, `dheya`, `peya`, `stheya`, `jñeya`, `jeya`, `neya`, `bhavya`, `śravya`, `labhya`, `śakya`, `stutya`, `śiṣya`, `itya`, `kārya`, `hārya`, `dhārya`, `smārya`, `vācya`, `tyājya`, `pāṭhya`, `grāhya`, `gamya`, `bhedya`.
  - Total = `18 + 16 + 24 = 58/58 PASS`.
- **P19.2 (Full 24-form consonant-stem declensions in `nn` — 120/120 forms):**
  - `rājan` masc (24/24: `rājā, rājānau, rājānaḥ, rājānam, rājānau, rājñaḥ, rājñā, rājabhyām, rājabhiḥ, rājñe, rājabhyām, rājabhyaḥ, rājñaḥ, rājabhyām, rājabhyaḥ, rājñaḥ, rājñoḥ, rājñām, rājñi, rājñoḥ, rājasu, rājan, rājānau, rājānaḥ`).
  - `ātman` masc (24/24: `ātmā, ātmānau, ..., ātmanā, ātmabhyām, ātmabhiḥ, ..., ātmasu, ātman`).
  - `karman` neut (24/24: `karma, karmaṇī, karmāṇi, ..., karmaṇā, karmabhyām, karmabhiḥ, ..., karmasu, karma`).
  - `bhagavat` masc (24/24: `bhagavān, bhagavantau, bhagavantaḥ, bhagavantam, bhagavantau, bhagavataḥ, bhagavatā, bhagavadbhyām, bhagavadbhiḥ, ..., bhagavatsu, bhagavan`).
  - `marut` masc (24/24: `marut, marutau, marutaḥ, marutam, marutau, marutaḥ, marutā, marudbhyām, marudbhiḥ, ..., marutsu, marut`).
  - Total = `5 × 24 = 120/120 PASS`.
- **P19.3 (Additional consonant-stem edge cases + Round 16/18 integration — 14/14 forms):**
  - `brahman` `8.4.2`+`8.4.37` (`brahmaṇā`, `brahmaṇi`, `brahmāṇaḥ`, voc `brahman`), `nāman` syncope (`nāma`, `nāmnī`, `nāmāni`, `nāmnā`), `jagat` neut (`jagat`, `jagatī`, `jaganti`), `suhṛd` (`suhṛt`, `suhṛdā`, `suhṛtsu`), plus Round 18 `tad_matup("dhana")` declined via `nn` (`dhanavān`, `dhanavantaḥ`, `dhanavatā`, `dhanavadbhiḥ`) — actually 18/18 checks!
- **P19.4 (Bilingual `vkvak` for `kṛtya` + consonant-stem nouns + 2 planted faults):**
  - `vkvak` `"तव्य"`, `"अनीयर्"`, `"यत्"` (`कृ+तव्य→कर्तव्यः`, `कृ+अनीयर्→करणीयः`, `कृ+यत्+नपुंसकलिङ्गम्→कार्यम्`, `दा+यत्+नपुंसकलिङ्गम्→देयम्`) and consonant-stem nouns (`राजन्+तृतीया+एकवचनम्→राज्ञा`, `भगवत्+प्रथमा+बहुवचनम्→भगवन्तः`, `कर्मन्+प्रथमा+बहुवचनम्→कर्माणि`, `मरुत्+तृतीया+बहुवचनम्→मरुद्भिः`) match across Devanagari & IAST.
  - **2 planted faults caught:** duplicate `kṛtya` (`"तव्य"` + `"अनीयर्"`) refused; mixing `kṛtya` (`"तव्य"`) with finite `"लट्"` refused.
- **P19.5 (Zero regressions across Rounds 9–18 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9–18 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
