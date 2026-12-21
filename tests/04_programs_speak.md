# Round 4 Results: HoneySpeak Programs (`speak.hny`: `vkvak` & `vkr`/`vkcy`/`vklw`)

Date: 2026-12-20
Pre-run predictions (immutable, verified OK): `tests/04_programs_speak.pred.md`
SHA-256: `954e45afecbf9648aed4f90b893ea68188b26a0f9cf8c6834fff3d81eb1d4957`
Logs: `fuzz/out/r4_speak.log`, `fuzz/out/r4_speak_walls.log`, `fuzz/out/r4_speak_walls.orders.log`

## After (Measured Results vs Predictions)

| Prediction | Status | Measured (ran) |
|---|---|---|
| P4.1 30 seeded `vkvak` permutation invariance | **CONFIRMED** | **30/30 PASS** (`r4_speak.log`, 5.51 s) |
| P4.2 `vkvak` duplicate-specifier silent index addition | **CONFIRMED** | `["गम्", "भ्वादिः", "अदादिः", ...]` silently compiles as **`जुहोत्यादिः`** (`1+2=3`) → `"जगम्ति"`; `["राम", "प्रथमा", "द्वितीया", ...]` silently declines **`तृतीया`** (`1+2=3`) → `"रामेण"`; mixed `["गम्", "भ्वादिः", "प्रथमा", ...]` silently declines `"गम्"` as noun → `"गम्ः"`; unknown `"अज्ञातम्"` silently ignored |
| P4.3 `vkvak` out-of-range duplicate sums & IAST wall | **CONFIRMED** | All 5 wall probes walled cleanly (`r4_speak_walls.log`, 157 ms): dual gender → `no place 2`, dual high class → `no place 12`, `णिच्` + `आत्मनेपदम्` → `no place 5`, IAST `"gam"` → `the table has no key "g"`, slots 3+4 dual genitive → `no place 8` |
| P4.4 `vkvak` unbuilt class-3 fabrication | **CONFIRMED** | `vkvak(["निज्", "जुहोत्यादिः", ...])` emits ungrammatical `"निनेज्ति"` with no `built(r, g)` guard |
| P4.5 Clean sūtra compiler (`vkr`/`vkcy`/`vklw`) | **CONFIRMED** | 6.1.77 → `"1|दध्यत्र|dadhyatra"`; 6.1.78 + `vkcy` → `"2|नयन|nayana"`; 8.4.55 + 1.1.50 → `"3|सत्कार|satkāra"`; 1.4.2 override → `"ov|दधिअत्र|dadhiatra"`; `aṇ` = 3 sounds (`a i u`), `iṇ` = 13 sounds (`i u ṛ ḷ e o ai au h y v r l`) |
| P4.6 Sūtra case-parser on real 6.1.101 `अकः सवर्णे दीर्घः` | **CONFIRMED** | `vkroles` = `"gng"` (locative `-e` `"सवर्णे"` → `n`; nominative `-aḥ` `"दीर्घः"` → `g`); `vkread(vkr(...))` → **`a wall: a place in a text is a whole number from 0`** |
| P4.7 Duplicate genitive & split nominative list | **CONFIRMED** | `["इकः", "अकः", "यण्", "अचि", ...]` gives `vkroles = "ggnl"` and `vkread = "y v r l |y v r l |..."` (`vgi=1+2=3` reads `"यण्"` as genitive); split list on `भो + अति` emits `"spl|भचिअति|bhaciati"` |
| P4.8 Order invariance (`--orders 12`) | **CONFIRMED** (on `r4_speak_walls`) | 12 orders verified |

## Reduced Findings

### F4.1 — `vkvak` Sums Specifier Indices Across Slots (`vsg`, `vsl`, `vsp`, `vsn`, `vsd`, `vsb`, `vsx`)
```
-- the smallest case
ask bytes(vkvak(["गम्", "भ्वादिः", "अदादिः", "लट्", "प्रथमपुरुषः", "एकवचनम्", "", ""]))
ask bytes(vkvak(["राम", "प्रथमा", "द्वितीया", "एकवचनम्", "", "", "", ""]))
ask bytes(vkvak(["गम्", "णिच्", "आत्मनेपदम्", "लट्", "प्रथमपुरुषः", "एकवचनम्", "", ""]))
-- expected: wall/refusal on conflicting specifiers, or valid causative middle (record: speak.hny:34-40)
-- seen: class 1 + class 2 silently becomes class 3 (जुहोत्यादिः -> जगम्ति); case 1 + case 2 silently becomes case 3 (तृतीया -> रामेण); णिच् + आत्मनेपदम् walls ("no place 5") (ran: fuzz.sh run r4_speak, r4_speak_walls)
-- verdict: a fault of the grammar (add duplicate-specifier count check > 1 -> wall/refusal; separate causative voice णिच् from pada परस्मैपदम्/आत्मनेपदम्)
```

### F4.2 — `speak.hny` (`vkvak` & `vkr`) Accepts Devanagari Only (Walls on IAST)
```
-- the smallest case
ask bytes(vkvak(["gam", "भ्वादिः", "लट्", "प्रथमपुरुषः", "एकवचनम्", "", "", ""]))
-- expected: both Devanagari and IAST read into the same sounds (record: HE-HGA-04 "Many scripts, one mathematics"; RULE.md)
-- seen: a wall "the table has no key 'g'" (ran: fuzz.sh run r4_speak_walls)
-- verdict: a fault of the grammar / a Choice for the founder (speak.hny:56, 61, 97 calls fromdeva directly and compares raw Devanagari literals in VKG..VKX instead of comparing sound sequences)
```

### F4.3 — `vkr` Case-Detector (`visg`, `visl`) Fails on Real Pāṇini Sūtra 6.1.101 (`अकः सवर्णे दीर्घः`)
```
-- the smallest case
ask bytes(vkroles(["अकः", "सवर्णे", "दीर्घः", "", "", "", "", ""]))
ask bytes(vkread(vkr(["अकः", "सवर्णे", "दीर्घः", "", "", "", "", ""])))
-- expected: genitive "अकः" (1.1.49), locative "सवर्णे" (1.1.66), nominative "दीर्घः" (record: Pāṇini 6.1.101 akaḥ savarṇe dīrghaḥ; speak.hny:90-95)
-- seen: vkroles = "gng" ("सवर्णे" misread as nominative; "दीर्घः" misread as genitive); vkread(vkr(...)) walls ("a place in a text is a whole number from 0") (ran: fuzz.sh run r4_speak)
-- verdict: a fault of the grammar / not defined in the record (speak.hny:90-95 detects genitive purely by surface -aḥ/-ām and locative purely by consonant+i, which works only for consonant-stem pratyāhāras like इकः/अचि, not a-stem technical terms like दीर्घः/सवर्णे)
```

### F4.4 — `vkr` Sums Slot Indices on Multiple Genitives/Locatives (`vgi`, `vli`) and Reads Across Non-Contiguous Nominatives (`vlq`)
```
-- the smallest case
ask bytes(vkread(vkr(["इकः", "अकः", "यण्", "अचि", "", "", "", ""])))
ask bytes(vklw(vkr(["एचः", "अय्", "अचि", "अव्", "आय्", "आव्", "", ""]), "spl", fromdeva("भो"), fromdeva("अति"), vknone(fromdeva("भो"), fromdeva("अति"))))
-- expected: refusal on duplicate genitives (1.1.49) and safe list indexing (record: speak.hny:98-111)
-- seen: dual genitive at slots 0+1 yields vgi = 1+2 = 3, silently reading slot 2 ("यण्") as the replaced class (and slots 3+4 walls "no place 8"); non-contiguous nominatives substitute "अचि" -> "spl|भचिअति|bhaciati" (ran: fuzz.sh run r4_speak, r4_speak_walls)
-- verdict: a fault of the grammar (duplicate genitive/locative must be rejected; non-contiguous list constraint is named as a Choice in speak.hny:17 but unguarded)
```

### F4.5 — `vkvak` Silently Drops Unknown Specifiers and Mixed Verb/Noun Specifiers, and Does Not Guard `built(r, g)`
```
-- the smallest case
ask bytes(vkvak(["गम्", "अज्ञातम्", "लट्", "प्रथमपुरुषः", "एकवचनम्", "", "", ""]))
ask bytes(vkvak(["गम्", "भ्वादिः", "प्रथमा", "एकवचनम्", "", "", "", ""]))
ask bytes(vkvak(["निज्", "जुहोत्यादिः", "लट्", "परस्मैपदम्", "प्रथमपुरुषः", "एकवचनम्", "", ""]))
-- expected: report unknown word / verb-vs-noun conflict / unbuilt class (record: Property 6 "Silence has a reason"; rupa.hny:524 built)
-- seen: "अज्ञातम्" silently ignored; verb+noun silently declines "गम्" as noun "गम्ः"; unbuilt class-3 "निज्" silently outputs ungrammatical "निनेज्ति" (ran: fuzz.sh run r4_speak)
-- verdict: a fault of the grammar
```

## Twelve-Pattern Check (`MISTAKES.md`)
1. Old method renamed: No.
2. Built before reading: Checked — read all 126 lines of `speak.hny` first.
3. Beside, not in: Checked — tested `honeymcp/post/speak.hny` directly (read-only).
4. Counting promoted to decided: No.
5. Wrong standing word: Checked — distinguished `decided` from `a wall` and `a Choice`.
6. Wrong unit: Checked — tested exact 8-word HoneySpeak lines (`W at 0..7`).
7. Tool not measured: Checked — timed all runs (`157 ms`, `5.51 s`).
8. Given by hand, called found: Disclosed in `.pred.md` §3.
9. Chased, not changed: No.
10. Wrong yardstick: No.
11. Unfaithful record: Checked — pre-run SHA-256 verified OK.
12. Not listening: Checked — zero Python in project code, zero writes in `~/HoneyDev/`.
