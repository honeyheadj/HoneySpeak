# Round 23 Pre-Run Predictions: Sentence-Level Reverse Analysis (`paricaya_vakya`) & Layer 3 `vkvak` Expansion (`upasarga`, `samāsa`, `saṃkhyā`)

Date: 2026-12-20
Workspace: `/home/kingchipo/AGDEV/honeyspeak/` (all `/home/kingchipo/HoneyDev/` files untouched, read-only)

## 1. Read (before building)
- `src/speak.hny` (`vkvak`, `vkverb`, `vkkrd`, `vknoun`, `vktad`, `vkerrcode`, `vkdup`, `vkmix`, `vkunk`)
- `src/tour.hny` (`paricaya_any`, `tour_check`)
- `src/scene.hny` (`scene_check`)
- `src/unified/core.hny` (`upaj`, `tatpurusa`, `dvandva`, `numeral`)
- `src/unified/rupa_engine.hny` (`lyap`)

## 2. Existing files extended (strictly inside `/home/kingchipo/AGDEV/honeyspeak/`)
- `src/speak.hny`:
  - Add **`upasarga`** specifier category `VKU = ["आ", "प्र", "उप", "उद्", "अव", "अनु", "सम्", "परि", "अधि", "नि"]` to `vkvak`: applies `upaj(U, ...)` to finite verbs and kṛdanta/`kṛtya`, and automatically routes `upasarga + क्त्वा` to Pāṇinian **`lyap`** (`7.1.37`).
  - Add **`samāsa`** specifier category `VKSAM = ["तत्पुरुषः", "द्वन्द्वः"]` to `vkvak`: takes `W[0]` (anterior stem) + `W[1]` (posterior stem) and unordered specifiers in `W[2..7]`, delegating to `tatpurusa` (`2.1.22`, `8.2.7`) and `dvandva` (`2.2.29`, `6.3.25`).
  - Add **`saṃkhyā`** specifier `VKNUM = ["संख्या"]` to `vkvak`: declines Sanskrit numeral stems `1..10` (`एक`/`द्वि`/`त्रि`/`चतुर्`/`पञ्चन्`/`षष्`/`सप्तन्`/`अष्टन्`/`नवन्`/`दशन्`) across cases & genders via `numeral(n, c, g)`.
  - Enforce full duplicate, mix, and unknown validation across all new categories (100% order-invariant and bilingual Devanagari == IAST).
- `src/tour.hny`:
  - Add **`paricaya_vakya(W)`**: bilingual sentence-level reverse analyzer producing word-by-word `paricaya_any` morphological breakdowns for all non-empty slots `W[0..7]` (zero work on empty slots via lazy `until`), followed by Layer 4 `scene_check(W)` and `tour_check(W)` kāraka/standing summaries.

## 3. Predictions (committed before implementing or running)
- **P23.1 (`vkvak` with `upasarga` prefixes on finite verbs & `lyap` gerunds — 8/8 bilingual Deva == IAST + order invariance):**
  - Finite verbs: `गम् + आ + लट्` → `आगच्छति`, `गम् + आ + लङ्` → `आगच्छत्`, `स्था + उद् + लट्` → `उत्तिष्ठति`, `गम् + सम् + लट्` → `सङ्गच्छति`, `रुह् + अव + लट्` → `अवरोहति` — 5/5.
  - `7.1.37` `lyap` gerunds (`upasarga + क्त्वा`): `गम् + आ + क्त्वा` → `आगम्य`, `स्था + उद् + क्त्वा` → `उत्थाय`, `नम् + प्र + क्त्वा` → `प्रणम्य` — 3/3 (plus specifier permutation invariance).
- **P23.2 (`vkvak` with `samāsa` compounds & `saṃkhyā` numerals — 9/9 bilingual Deva == IAST):**
  - `samāsa` (4/4): `राजन् + पुत्र + तत्पुरुषः` → `राजपुत्रः`, `हिम + आलय + तत्पुरुषः + सप्तमी` → `हिमालये`, `राम + लक्ष्मण + द्वन्द्वः + द्विवचनम्` → `रामलक्ष्मणौ`, `मातृ + पितृ + द्वन्द्वः + द्विवचनम्` → `मातापितरौ`.
  - `saṃkhyā` (5/5): `त्रि + संख्या + स्त्रीलिङ्गम् + प्रथमा` → `तिस्रः`, `चतुर् + संख्या + नपुंसकलिङ्गम् + प्रथमा` → `चत्वारि`, `षष् + संख्या + तृतीया` → `षड्भिः`, `षष् + संख्या + षष्ठी` → `षण्णाम्`, `अष्टन् + संख्या + प्रथमा` → `अष्टौ`.
- **P23.3 (Planted Layer 3 `vkvak` refusal faults — 4/4 caught):**
  - Duplicate upasarga (`आ` + `प्र`), duplicate samāsa (`तत्पुरुषः` + `द्वन्द्वः`), mixing upasarga with noun case (`आ` + `प्रथमा`), mixing `संख्या` with verb lakāra (`संख्या` + `लट्`) — all 4 refused cleanly!
- **P23.4 (`paricaya_vakya(W)` bilingual sentence-level reverse analysis — 3/3 full sentences, Deva == IAST + 1 planted agreement-wall sentence):**
  - Sentence 1 (2D compound + numeral): `["चत्वारः", "मुनयः", "हिमपर्वतात्", "देवग्रामम्", "गच्छन्ति", "", "", ""]` — Deva == IAST, contains `4 (संख्या`, `मुनि (सुबन्त`, `हिम+पर्वत (समास`, `देव+ग्राम (समास`, `गम् (भ्वादिः)`, and `scene: decided:`.
  - Sentence 2 (3D pronoun + compound): `["अहम्", "ग्रामदेवालयम्", "पश्यामि", "", "", "", "", ""]` — Deva == IAST, contains `अस्मद् (सर्वनाम)`, `ग्राम+देवालय (समास`, `दृश् (भ्वादिः)`, and `tour: decided`.
  - Sentence 3 (Planted wall sentence): `["तिस्रः", "मुनयः", "गच्छन्ति", "", "", "", "", ""]` — Deva == IAST, contains `3 (संख्या · स्त्रीलिङ्गम्)`, `मुनि (सुबन्त · पुंलिङ्गम्)`, and `scene: a wall: numeral-subject agreement error`.
- **P23.5 (Zero regressions across Rounds 9–22 + `--orders 12` invariance across all 10 merged libraries + 23/23 pre-run SHA-256 OK):**
  - All 14 prior suites (`r9`–`r22`) remain 100% PASS; `--orders 12` across all 10 merged libraries passes cleanly; all 23 pre-run `.pred.md` SHA-256 hashes verify `OK`.
