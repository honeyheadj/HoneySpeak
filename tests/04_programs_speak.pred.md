# Round 4 Pre-Run Predictions: HoneySpeak Programs (`speak.hny`: `vkvak` & `vkr`/`vkcy`/`vklw`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (read-only joins from `/home/kingchipo/HoneyDev/honeymcp/post/`)

## 1. Read (before building)
- `/home/kingchipo/HoneyDev/honeymcp/post/speak.hny`: entire file (lines 1–126) covering `vkvak` (`vsg`, `vsl`, `vsp`, `vsn`, `vsd`, `vsb`, `vsx`, `vkone`, `vkverb`, `vknoun`) and sūtra compiler (`vkr`, `vkcy`, `vklw`, `vknone`, `vkroles`, `vkread`, `visg`, `visl`, `visn`, `vgi`, `vli`, `vpb2`, `vnear`, `vlq`).
- `/home/kingchipo/HoneyDev/honeymcp/post/RULE.md`: "Programs written in Honey Speak (`post/speak.hny`, joined after `rupa.hny`)".

## 2. Existing files continued
- Continues Round 3 (`tests/03_sandhi_undo.md`) and Phase 0 harness (`fuzz/fuzz.sh`).
- Probes read-only `/home/kingchipo/HoneyDev/honeymcp/post/rupa.hny` + `/home/kingchipo/HoneyDev/honeymcp/post/speak.hny`.

## 3. From my hand (everything constructed here)
- Seeded Honey V1 generator (`fuzz/r4_speak.hny`) building:
  1. 30 seeded valid `vkvak` lines (verbs & nouns) + random permutations of slots `1..7` to test **slot-order permutation invariance**.
  2. Adversarial `vkvak` lines: duplicate class (`भ्वादिः` + `अदादिः`), duplicate case (`प्रथमा` + `द्वितीया`), mixed verb+noun specifiers (`भ्वादिः` + `प्रथमा`), unknown specifier (`अज्ञातम्`), unbuilt class-3 root (`निज्`), and separate wall probes (`fuzz/r4_speak_walls.hny`) for out-of-range summed indices (`पुंलिङ्गम्` + `नपुंसकलिङ्गम्`, `तुदादिः` + `रुधादिः`, `णिच्` + `आत्मनेपदम्`, IAST input `"gam"`).
  3. Clean sūtra compiler tests (`vkr`, `vkcy`, `vklw`, `vkread`): 6.1.77 `इकः यण् अचि`, 6.1.78 `एचः अय् अव् आय् आव्` with anuvṛtti from 6.1.77, 8.4.55 `झलाम् चर् खरि` (1.1.50 nearest-in-place), 1.4.2 later-rule override, and `aṇ` vs `iṇ` pratyāhāra lengths.
  4. Adversarial sūtra lines: real Pāṇini sūtra 6.1.101 `अकः सवर्णे दीर्घः` (testing `-e` locative and `-aḥ` masculine nominative misclassification), duplicate genitives (`इकः` + `अकः`), and split nominative list (`अय्` + `अचि` + `अव्`).

## 4. Predictions (committed before running)
- **P4.1 (`vkvak` permutation invariance):** All 30 seeded valid `vkvak` lines will produce **30/30 byte-identical outputs** when slots `1..7` are permuted.
- **P4.2 (`vkvak` duplicate-specifier silent index addition):**
  - `vkvak(["गम्", "भ्वादिः", "अदादिः", "लट्", "प्रथमपुरुषः", "एकवचनम्", "", ""])` will NOT wall or refuse; it will silently sum `1 + 2 = 3` and print **`जुहोत्यादिः`**!
  - `vkvak(["राम", "प्रथमा", "द्वितीया", "एकवचनम्", "", "", "", ""])` will silently sum `1 + 2 = 3` and decline **`तृतीया`** (`रामेण`)!
  - `vkvak(["गम्", "भ्वादिः", "प्रथमा", "एकवचनम्", "", "", "", ""])` will silently switch to `vknoun` and decline `"गम्"` as a noun stem (ignoring `"भ्वादिः"`).
- **P4.3 (`vkvak` out-of-range duplicate sums & IAST wall):** In `r4_speak_walls.hny`:
  - `["राम", "पुंलिङ्गम्", "नपुंसकलिङ्गम्", ...]` (`vsx = 3`, `vkx = 2`) will **WALL** (`VKX` has length 2).
  - `["गम्", "तुदादिः", "रुधादिः", ...]` (`vsg = 13`) will **WALL** (`VKG` has length 10).
  - `["गम्", "णिच्", "आत्मनेपदम्", ...]` (`vsd = 6`, `vkv = 5`) will **WALL** (`VKDN` has length 4).
  - `["gam", "भ्वादिः", ...]` will **WALL** in `fromdeva("gam")`.
- **P4.4 (`vkvak` unbuilt class-3 fabrication):** `vkvak(["निज्", "जुहोत्यादिः", "लट्", "परस्मैपदम्", "प्रथमपुरुषः", "एकवचनम्", "", ""])` will emit ungrammatical `"निनेज्ति"` without warning that `built(nij, 3) == 0`.
- **P4.5 (Clean sūtra compiler `vkr`/`vkcy`/`vklw`):**
  - `6.1.77` (`इकः यण् अचि`) on `दधि` + `अत्र` → `"1|दध्यत्र|dadhyatra"`.
  - `6.1.78` (`एचः अय् अव् आय् आव्`) inheriting `अचि` via `vkcy` on `ने` + `अन` → `"2|नयन|nayana"`.
  - `8.4.55` (`झलाम् चर् खरि`) on `लभ्` + `स्यते` (or `तत्`? Use `सद्` + `कार` → `सत्कार`) → `"3|सत्कार|satkāra"` via 1.1.50 nearest-in-place.
  - `aṇ` reads 3 sounds (`a i u`), `iṇ` reads 14 sounds (`i u ṛ ḷ e o ai au h y v r l` — 13 sounds! Wait: `i u ṛ ḷ` (4) + `e o` (2) + `ai au` (2) + `h y v r` (4) + `l` (1) = 13 sounds!).
- **P4.6 (Sūtra case-parser misclassification of real Pāṇini sūtra 6.1.101 `अकः सवर्णे दीर्घः`):**
  - `vkroles(["अकः", "सवर्णे", "दीर्घः", "", "", "", "", ""])` will output **`"gng"`** (misclassifying locative `"सवर्णे"` as nominative `"n"` AND misclassifying nominative `"दीर्घः"` as genitive `"g"`!).
  - And `vkr` will compute `vgi = 1 + 3 = 4`, reading empty `W at 3` as the genitive stem!
- **P4.7 (Sūtra duplicate genitive & non-contiguous nominative list):**
  - `vkroles(["इकः", "अकः", "यण्", "अचि", "", "", "", ""])` gives `"ggnl"`, and `vgi = 1 + 2 = 3`, so `vkr` reads `W at 2 = "यण्"` as the genitive stem instead of `"इकः"` or `"अकः"`!
  - Split list `["एचः", "अय्", "अचि", "अव्", "आय्", "आव्", "", ""]` on `भो` + `अति` (`o` is index 1 of `ec`) will substitute `"अचि"` instead of `"अव्"`!
- **P4.8 (Order invariance):** Running `r4_speak.hny` with `--orders 12` yields identical results across all 12 orders.
