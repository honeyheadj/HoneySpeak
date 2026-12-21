# Round 16 Pre-Run Predictions: Secondary Conjugations (`san` Desiderative), Kṛdanta Non-Finite Verbals (`tumun`/`kta`/`ktavatu`/`ktvā`/`lyap`/`śatṛ`/`śānac`) & `samāsa` Compounds

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/unified/core.hny` (`nn`, `jn`, `rmsp`, `upaj`, `natva`)
- `src/unified/rupa_engine.hny` (`cjoin`, `K15`, `K66`, `anit_rg`, `lut_it`, `lut_r0`, `lrt_am`, `gr`, `abh_lit`, `cstem`, `pform`, `psg`, `sat59`, `ln_s59`)
- `src/speak.hny` (`VKDC`, `vkvak`, `vkverb`, `vkone`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/unified/core.hny`: add Pāṇinian nominal compounding **`samāsa`** (`sam_join(a, b)`, `tatpurusa(a, b, k, g)`, `dvandva(a, b, k, g)`) implementing `2.1.22` `tatpuruṣa`, `2.2.29` `dvandva`, `2.4.26` posterior gender, `8.2.7` `n`-stem truncation (`rājan→rāja`), and `6.3.25` `ānaṅ ṛto dvandve` (`mātṛ+pitṛ→mātāpitarau`).
- `src/unified/rupa_engine.hny`:
  - Add **`san` desiderative** (`3.1.7`, `6.4.16`, `7.1.100–102`, `7.2.12`, `7.4.54–58`, `7.4.79`: `san_st(r, g)`, `san_form(r, g, v, k)`, `san_mform(r, g, m, v, k)`).
  - Add **Kṛdanta non-finite verbals**:
    - `tumun(r, g)` & `tumun_caus(r, g)` (`3.3.10` infinitive, reusing `lut_it` + `cjoin`);
    - `kta_st(r, g)`, `kta(r, g, k, gen)`, `kta_caus(r, g)`, `ktavatu(r, g)`, `ktavatu_m(r, g)` (`3.2.102`, `1.1.26`, `6.4.37`, `7.4.40–46`, `8.2.42–52`);
    - `ktva(r, g)` & `ktva_caus(r, g)` (`3.4.21`), `lyap(p, r, g)` (`7.1.37`, `6.1.71` `tuk`, `8.4.14` `natva`, `8.4.61` `utthāya`);
    - `satr(r, g)` & `satr_m(r, g)` (`3.2.124`, `7.1.78` `dadat`), `sanac(r, g)` (`7.2.82–83` `māna`/`āna`/`āsīna`, `8.4.2` `natva`), `sanac_pas(r, g)` (`kriyamāṇa`/`dṛśyamāna`).
- `src/speak.hny`: add bilingual `"सन्"`/`"सन्नन्तम्"` (desiderative) and kṛdanta specifiers `"तुमुन्"`, `"क्त"`, `"क्तवतु"`, `"क्त्वा"`, `"शतृ"`, `"शानच्"` to `vkvak`, with Devanagari/IAST parity and duplicate/conflict refusal.

## 3. Predictions (committed before implementing or running)
- **P16.1 (`san` desiderative — 30/30 forms):**
  - 26 distinct roots (`bubhūṣati`, `cikīrṣati`, `jihīrṣati`, `mumūrṣati`, `ninīṣati`, `pipāsati`, `jijñāsate`, `śuśrūṣate`, `tuṣṭūṣati`, `tiṣṭhāsati`, `jigīṣati`, `cikīṣati`, `ditsati`, `dhitsati`, `lipsate`, `śikṣate`, `īpsati`, `jighṛkṣati`, `jighāṃsati`, `mumukṣati`, `didṛkṣate`, `vivakṣati`, `jigamiṣati`, `pipakṣati`, `bibhitsati`, `pipaṭhiṣati`) + 4 mood/voice forms (`bubhūṣet` opt, `bubhūṣatu` imp, `abubhūṣat` impf, `cikīrṣante` 3pl mid) = **30/30 PASS**.
- **P16.2 (`tumun` infinitive — 22/22 forms):**
  - `bhavitum`, `paṭhitum`, `edhitum`, `corayitum`, `bhāvayitum`, `grahītum`, `netum`, `kartum`, `śrotum`, `jetum`, `dātum`, `sthātum`, `pātum`, `vaktum`, `boddhum`, `dagdhum`, `labdhum`, `draṣṭum`, `sraṣṭum`, `gantum`, `deṣṭum`, `dogdhum` = **22/22 PASS**.
- **P16.3 (`kta`, `ktavatu`, `ktvā`, `lyap` — 56/56 forms):**
  - `kta` stems (24): `bhūta`, `kṛta`, `gata`, `hata`, `nata`, `mata`, `jāta`, `datta`, `hita`, `sthita`, `pīta`, `bhinna`, `pūrṇa`, `ukta`, `supta`, `iṣṭa`, `dṛṣṭa`, `labdha`, `buddha`, `ruddha`, `diṣṭa`, `mukta`, `paṭhita`, `corita`.
  - Declined `kta` (3 genders via `nn`, 3) + `ktavatu` masc nom sg (3): `kṛtaḥ`, `kṛtā`, `kṛtam`; `kṛtavān`, `gatavān`, `dṛṣṭavān`.
  - `ktvā` gerunds (14): `bhūtvā`, `kṛtvā`, `gatvā`, `dattvā`, `sthitvā`, `pītvā`, `uktvā`, `dṛṣṭvā`, `labdhvā`, `bhittvā`, `muktvā`, `paṭhitvā`, `corayitvā`, `bhāvayitvā`.
  - `lyap` prefixed gerunds (12): `vijitya`, `prakṛtya`, `āhṛtya`, `upaśrutya`, `anubhūya`, `ānīya`, `ādāya`, `prasthāya`, `utthāya`, `āgamya`, `praṇamya`, `praviśya`.
  - Total = `24 + 6 + 14 + 12 = 56/56 PASS`.
- **P16.4 (`śatṛ`/`śānac` present participles + `samāsa` compounds + bilingual `vkvak` + 2 planted faults):**
  - `śatṛ` nom sg masc (8): `bhavan`, `gacchan`, `paśyan`, `kurvan`, `dadat` (`7.1.78` no `n`!), `śṛṇvan`, `corayan`, `san`.
  - `śānac` active & passive stems (8): `labhamāna`, `edhamāna`, `corayamāṇa`, `kurvāṇa`, `dadāna`, `śṛṇvāna`, `āsīna`, `kriyamāṇa`.
  - `samāsa` (`tatpuruṣa` 8 + `dvandva` 5 = 13): `himālayaḥ`, `devālayaḥ`, `sūryodayaḥ`, `rājaputraḥ`, `nadītīram`, `vṛkṣamūlam`, `sajjanaḥ`, `vāgīśaḥ`; `rāmalakṣmaṇau`, `sūryacandrau`, `mātāpitarau` (`6.3.25`!), `sītārāmau`, `vanaparvatau`.
  - Bilingual `vkvak`: `"सन्"` (`भू`→`बुभूषति`, `कृ`→`चिकीर्षति`), `"तुमुन्"` (`कृ`→`कर्तुम्`), `"क्त"` (`कृ`→`कृतः`), `"क्त्वा"` (`गम्`→`गत्वा`), `"शतृ"` (`गम्`→`गच्छन्`) matching Devanagari == IAST + 2 planted faults (duplicate `"सन्"`/`"णिच्"` refused or duplicate kṛdanta `"तुमुन्"` + `"क्त्वा"` refused; mixing `"तुमुन्"` with `"लट्"` refused).
- **P16.5 (Zero regressions across Rounds 9–15 + `--orders 12` invariance across all 10 merged libraries):**
  - Rounds 9–15 all remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly.
