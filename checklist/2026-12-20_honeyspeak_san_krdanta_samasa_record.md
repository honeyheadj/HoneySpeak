# HoneySpeak `san` Desiderative, Kṛdanta Non-Finites & `samāsa` Compounds Checklist Record

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/`
Read-only boundary: `/home/kingchipo/HoneyDev/` (zero writes performed).

## Verified Deliverables (Round 16 — 100% First-Run Sweep)
- [x] Pre-hashed Round 16 prediction sheet (`tests/16_san_krdanta_samasa.pred.md`, SHA-256 `1714431e5c71ec37867ed57b713540536291ce7ae9365b93e19fd95f47a76907` verified OK; all 16 `.pred.md` files R1–R16 verified OK).
- [x] `san` desiderative (`3.1.7`, `san_st`/`san_form`/`san_mform` in `src/unified/rupa_engine.hny`): **30/30** forms PASS (`[26, 4]`).
- [x] Kṛdanta non-finite verbals in `src/unified/rupa_engine.hny` (940 lines):
  - `tumun` infinitive (`3.3.10`): **22/22** PASS.
  - `kta` (24), declined `kta` & `ktavatu` (6), `ktvā` (14), `lyap` (12 incl. `6.1.71` `tuk`, `8.4.14` `praṇamya`, `8.4.61` `utthāya`): **56/56** PASS.
  - `śatṛ` (8 incl. `7.1.78` `dadat`) & `śānac` active/passive (8 incl. `7.2.83` `āsīna`, `8.4.2` `kurvāṇa`/`corayamāṇa`/`kriyamāṇa`): **16/16** PASS.
- [x] `samāsa` nominal compounding in `src/unified/core.hny` (229 lines): `tatpurusa` (`2.1.22`, `8.2.7` `rājaputraḥ`) & `dvandva` (`2.2.29`, `6.3.25` `mātāpitarau`) — **13/13** PASS.
- [x] Bilingual `vkvak` in `src/speak.hny` (183 lines): `"सन्"`/`"सन्नन्तम्"` + 6 kṛdantas (`तुमुन्`, `क्त`, `क्तवतु`, `क्त्वा`, `शतृ`, `शानच्`) + 2/2 planted faults caught (`5.827 s` on Run 1!).
- [x] Zero regressions across Rounds 9–15 (`EXIT=0`, all `ALL_PASS=1`) + Round 16 `--orders 12` invariance across all 10 merged libraries (`2,074` source lines / `1,500` active merged lines, `1m15.107s`).
- [x] Round 16 report written (`tests/16_san_krdanta_samasa.md`) and spec updated to **v1.0-rc2** (`spec/HONEYSPEAK_SPEC.md`).
