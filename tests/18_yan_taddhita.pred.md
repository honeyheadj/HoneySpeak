# Round 18 Pre-Run Predictions: `yaṅ` Intensive Secondary Conjugation & `taddhita` Secondary Nominal Derivation

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`nn`, `sam_n`, `tatpurusa`, `dvandva`, `natva`, `vjn`)
- `src/unified/rupa_engine.hny` (`san_st`, `san_form`, `c0`, `kc`, `ua`, `K66`, `vrv`, `TINA`, `thm`, `ipf`, `cons2`, `nnt`)
- `src/speak.hny` (`VKDC`, `VKDS`, `VKK`, `vkvak`, `vkverb`, `vknoun`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: add Pāṇinian **`taddhita`** secondary nominal derivation:
  - `tad_tva(s)` & `tad_ta(s)` (`5.1.119` `tasya bhāvas tvatalau`, `8.2.7` `n`-drop);
  - `tad_matup(s)` & `tad_matup_m(s)` (`5.2.94` `matup`, `8.2.9` `mād upadhāyāś ca matvor vaḥ`, `8.3.59` `āyuṣmān`/`jyotiṣmān`, `6.4.14` `-vān`/`-mān`);
  - `adivrd(s)` (`7.2.117` `taddhiteṣv acām ādeḥ`), `tad_an(s)` (`4.1.92`, `6.4.146` `or guṇaḥ`, `6.4.148` `yasyeti ca`), `tad_in(s)` (`4.1.95` `ata iñ`), `tad_dhak(s)` (`4.1.120` `strībhyo ḍhak`), and `tad_cha(s)` (`4.2.114` `vṛddhāc chaḥ`).
- `src/unified/rupa_engine.hny`: add **`yaṅ` intensive** (`3.1.22`, `1.3.12` middle, `7.4.82` `guṇo yaṅlukoḥ`, `7.4.83` `dīrgho'kitaḥ`, `7.4.85` `nug ato'nunāsikāntasya`, `7.4.90–91` `rīk`, `7.4.25–29`, `6.4.66`, `8.3.61`: `yan_st(r)`, `yan_form(r, k)`, `yan_mform(r, m, k)`).
- `src/speak.hny`: add bilingual `"यङ्"`/`"यङन्तम्"` (intensive, mutually exclusive with `"णिच्"` and `"सन्"`) and 6 `taddhita` specifiers (`"त्व"`, `"ता"`, `"मतुप्"`, `"अण्"`, `"इञ्"`, `"ढक्"`) to `vkvak`, with Devanagari/IAST parity and duplicate/conflict refusal.

## 3. Predictions (committed before implementing or running)
- **P18.1 (`yaṅ` intensive — 36/36 forms):**
  - 32 distinct roots across all `yaṅ` abhyāsa rules:
    - `7.4.82` `e/o` (14): `bobhūyate`, `nenīyate`, `jejīyate`, `śośrūyate`, `toṣṭūyate`, `dodhūyate`, `rorudyate`, `vevidyate`, `bebhidyate`, `bobudhyate`, `dediśyate`, `lelīyate`, `dedīyate`, `teṣṭhīyate`
    - `7.4.83` `ā` (7): `pāpacyate`, `pāpaṭhyate`, `pāpatyate`, `yāyāyate`, `jājñāyate`, `lālabhyate`, `vāvacyate`
    - `7.4.85` nasal `nuk` (5): `jaṅgamyate`, `jaṅghanyate`, `nannamyate`, `jañjanyate`, `bambhramyate`
    - `7.4.90–91` `rīk` / `6.1.19` (6): `cekrīyate`, `jehrīyate`, `bebhrīyate`, `sāsmaryate`, `darīdṛśyate`, `soṣupyate`
  - Plus 4 mood/number forms (`bobhūyeta` opt, `bobhūyatām` imp, `abobhūyata` impf, `cekrīyante` 3pl) = **36/36 PASS**.
- **P18.2 (`taddhita` abstract `-tva`/`-tā` & possessive `matup` — 24/24 forms):**
  - `-tva` (5): `devatvam`, `munitvam`, `gurutvam`, `rājatvam`, `ātmatvam`.
  - `-tā` (5): `devatā`, `munitā`, `gurutā`, `rājatā`, `mitratā`.
  - `matup` (`8.2.9` `-vat` vs `-mat` + `8.3.59` `ṣatva` + `6.4.14` `-vān`/`-mān`, 14): `dhanavān`, `balavān`, `vidyāvān`, `bhagavān`, `yaśasvān`, `tejasvān`, `guṇavān`, `buddhimān`, `śrīmān`, `dhīmān`, `hanumān`, `bhānumān`, `āyuṣmān`, `jyotiṣmān`.
  - Total = `5 + 5 + 14 = 24/24 PASS`.
- **P18.3 (`taddhita` ādi-vṛddhi `aṇ`, `iñ`, `ḍhak`, `cha` — 25/25 forms):**
  - `aṇ` (`4.1.92` + `6.4.146`/`148`, 11): `vāsudevaḥ`, `śaivaḥ`, `bauddhaḥ`, `pārthaḥ`, `daivaḥ`, `kauravaḥ`, `rāghavaḥ`, `mānavaḥ`, `vaiṣṇavaḥ`, `yādavaḥ`, `pāṇḍavaḥ`.
  - `iñ` (`4.1.95`, 5): `dāśarathiḥ`, `dākṣiḥ`, `saumitriḥ`, `jānakiḥ`, `vālmīkiḥ`.
  - `ḍhak` (`4.1.120`, 5): `kaunteyaḥ`, `gāṅgeyaḥ`, `rādheyaḥ`, `vainateyaḥ`, `ātreyaḥ`.
  - `cha` (`4.2.114`, 4): `pāṇinīyaḥ`, `bhāratīyaḥ`, `rāṣṭrīyaḥ`, `śāstrīyaḥ`.
  - Total = `11 + 5 + 5 + 4 = 25/25 PASS`.
- **P18.4 (Bilingual `vkvak` `"यङ्"` & 6 `taddhita` specifiers + 2 planted faults):**
  - `"यङ्"` (`भू`→`बोभूयते`, `कृ`→`चेक्रीयते`) and `taddhita` (`देव+त्व`→`देवत्वम्`, `धन+मतुप्`→`धनवान्`, `श्री+मतुप्`→`श्रीमान्`, `रघु+अण्`→`राघवः`, `दशरथ+इञ्`→`दाशरथिः`, `कुन्ति+ढक्`→`कौन्तेयः`) match across Devanagari & IAST.
  - **2 planted faults caught:** (1) conflicting secondary conjugations (`"यङ्"` + `"सन्"` or `"यङ्"` + `"णिच्"`) and duplicate `taddhita` (`"त्व"` + `"ता"`) refused; (2) mixing `taddhita` (`"मतुप्"`) with verb specifier (`"लट्"`) refused.
- **P18.5 (Zero regressions across Rounds 9–17 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9–17 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
