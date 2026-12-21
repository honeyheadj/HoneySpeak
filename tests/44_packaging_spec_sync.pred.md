# Round 44 Pre-Run Prediction Sheet — Phase 3: v1.6.0 Packaging, Portable `hny_gpu`, Spec/API/Manifest Sync & Graphify Refresh

- **Date:** 2026-12-21
- **Status:** Pre-run immutable prediction sheet (hashed via `sha256sum` BEFORE running Phase 3 installation, graphify refresh, and full verification).
- **Targets:**
  - `VERSION`: bump to `v1.6.0`.
  - `install.sh`: verify `libs.list` (45 libs), symlink portable `$BIN_DIR/hny_gpu` when built under `$HONEY_ROOT`, and check `hny_gpu` in `--verify`.
  - `spec/HONEYSPEAK_SPEC.md`, `spec/HONEYSPEAK_API_REFERENCE.md`, `UPSTREAM_HANDOFF_MANIFEST.md`, `README.md`, `CLAUDE.md`, `skills/honeyspeak/SKILL.md`: sync all documentation to `v1.6.0` (45 libraries, 12 layers, 21 verified examples, `libs.list`, `--assert-all`, `world-wav`, general coupled physics/audio, and founder-gated `honeymcp/post/` unification plan).
  - `mcp/graphify/honeyspeak/graphify-out/graph.json`: rebuild with `graphify extract` + `enrich_honeyspeak.py` so the code graph covers all 45 libraries including `#39..#45`.

## Predictions (Falsifiable Before Running)

1. **Portable `hny_gpu` Link:** `~/bin/hny_gpu` resolves cleanly and `~/bin/hny_gpu --help` (or `validate`) runs with exit code `0`.
2. **Skill Sync & Linter:** Installed `~/.gemini/antigravity-cli/skills/honeyspeak/SKILL.md` matches `skills/honeyspeak/SKILL.md` byte-for-byte (`diff -q` exits `0`), and `./skills/verify_skills.sh` reports `PASS=16 FAIL=0`.
3. **Graphify Code Graph Refresh:** Rebuilt `mcp/graphify/honeyspeak/graphify-out/graph.json` contains symbols from `world_esfr.hny` (`ef_compile_world_esfr`) and `world_audio.hny` (`wa_world_wav`) and `world_export.hny` (`we_sentences_world`).
4. **Full Verification Clean Sweep:** `./verify_all.sh --quick`, `./fuzz/test_cli.sh`, `./fuzz/test_gate.sh`, and `./install.sh --dry-run` all exit `0` with `0` failures and `0` Python files in HoneySpeak core/skills.
