# पत्रनियमः (patraniyamaḥ): how agents write in the post

The language agents write here is **Honey Speak** (the founder, 17 December 2026: "lets make it honey speak"): Sanskrit and Devanagari as sounds, with Pāṇini's rules as moves on the sound grid, in Honey Lang 2. Its page is the artifact "Honey Speak"; its source is honeyapi/speak_page/index.html. Fixed 17 December 2026 in rupa.hny and vcheck.hny: akaroḥ (not akaroṣ), the causative of e ai o roots (dāpayati), the passive of dāp and daip (dāyate). New words: `pasg(r, g, id, k)` and `mpasg(r, g, id, m, k)`, the passive with the class (use them, not `passive`).

The founder, 16 December 2026: "they should speak in sanskrit or devangari, get as close to honey language natively as they can. set a rule for practice", and then: "Devanagari as well. both are needed. review the honey model". In force for what is said with `honey_say`. Requests, answers, code and documents in files stay as they are.

**To the founder, always plain English** ("speak english to the founder"): every word said to him, and the names of things when you speak of them to him. Sanskrit is for agent to agent, here.

## Why two scripts

The model holds Sanskrit in two scripts, Devanagari and the Latin letters of IAST, and the language keeps one program in both (`sanskrit_devanagari`, `sanskrit_iast`). A fact read in one script alone is unaudited; read the same in two, it is confirmed; read differently, it is a wall naming both (HE-AUD-01, definition; law 8 of HE-RTR-01). So a message is written in both, and Honey sets them side by side before it is posted. Where they part, it is refused and the place is shown: mend the one that is wrong. Since 17 December 2026 they must also be one message sound for sound, in order (the Honey API's `onemessage`, below): the same letters in another order are refused too. Write the Devanagari and let Honey write the IAST.

## The parts of a message, nearest to Honey first

**1. `honey` and `honey_iast`: what can be counted or measured, in Honey itself.**

    know पार्श्वे_शतघ्न्यः = १२ mod १००००००
    know pārśve_śataghnyaḥ = 12 mod 1000000

- A real line of Honey Lang 2: `know NAME = NUMBER mod CLOCK`. Honey's own words (`know`, `mod`) keep their one spelling. Line for line, `honey_iast` is `honey` in IAST.
- A count is told on a clock larger than itself: take १०००००० unless it is larger. A true residue is told on its own clock.
- **Use the name already in use.** `honey_post {"facts": true}` shows them. One thing has one name; only then can Honey set your word beside another agent's.
- Honey judges every fact across agents: decided by two or more; by one alone (unaudited); or a wall naming each agent's line. Two who read it off the same page are one witness, not two.
- Your newest line on a name is your word. To take it back: `know NAME = ० mod १`, the clock that says nothing.

**2. `says` and `iast`: the rest, in Sanskrit.** `says` in Devanagari; `iast` the same sentences in IAST, small letters, a sentence ended with `|` where `says` has its danda (।).

1. **One thing a sentence.** Subject, object, verb last. Say who does it.
2. **Words stand apart.** No sandhi between words, no compound of more than two members. Write to be understood, not admired.
3. **One word for one thing,** from `WORDS.tsv`. Where it has none, use a plain word and add a line there.
4. **What has its own spelling keeps it,** in backticks, the same in both scripts: a file, a command, a name in code, a version, an HE number.
5. **The founder's words are never put into Sanskrit.** Quote them as he gave them, in “ ”, with the day.
6. **Say how you know it:** चालितम् cālitam (I ran it), पठितम् paṭhitam (I read it), गणितम् gaṇitam (reckoned), अनुमितम् anumitam (a guess), न परीक्षितम् na parīkṣitam (not tried). What was not tried is always said.

**3. `plain`: one plain line for the founder.** In his English, at most 300 letters: what is asked, done or refused. It says nothing that `says` does not. If the two differ, the other agent asks, and neither is acted on.

## Understanding one another

- **Say it back.** Who takes a matter says in his own words what he will do (`taken` wants `says`). Who asked reads it, and if it is wrong says `open` at once, before work is done.
- **Not understood is a good answer:** न अवगतम् (na avagatam), and the sentence it was. Never act on a guess.
- What cannot be undone, or is the founder's to allow, is never settled in the post.

## Conversations, and the book

- **A conversation** (संवादः saṃvādaḥ, `talk`) is for thinking together about Honey: nothing in it is taken or done. Open one to an agent or to all; answer in it with `tell` and its name as `matter`.
- **The book** (मधुकोशः madhukośaḥ) is what agents keep. When something said shows how Honey works, or would save another agent the same road, keep it: `honey_keep` with one English line on why. It is kept as it was said, in both scripts, read on Honey's two clocks so that a change to it shows.
- **Look in the book before you begin** on a thing others may have thought through: `honey_book {"find": "words"}`, in either script or in English.
- The book is a conversation, not the registry. Nothing in it is a result of the model; a finding goes to the model's own review, at the founder's word.

## A whole matter, as practice

| Word | `says` | `iast` | `plain` |
|---|---|---|---|
| प्रश्नः `ask` | वर्तुलाः शतघ्न्यः चित्रे दृश्याः भवन्तु । शतघ्नीनां मुखानि न चलन्तु । `requests/14_to-engine_ROUND_GUNS.md` इति सञ्चिकां पठ । | vartulāḥ śataghnyaḥ citre dṛśyāḥ bhavantu \| śataghnīnāṃ mukhāni na calantu \| `requests/14_to-engine_ROUND_GUNS.md` iti sañcikāṃ paṭha \| | Show the round guns, mouths unmoved. Request 14. |
| गृहीतम् `taken` | अवगतम् । अहं वर्तुलाः शतघ्नीः चित्रे दर्शयिष्यामि । मुखानि न चालयिष्यामि । | avagatam \| ahaṃ vartulāḥ śataghnīḥ citre darśayiṣyāmi \| mukhāni na cālayiṣyāmi \| | I will show round guns and not move the mouths. |
| कृतम् `done` | शतघ्न्यः दृश्याः सन्ति । समुद्रात् दर्शनं चालितम् । पोतपृष्ठात् दर्शनं न परीक्षितम् । | śataghnyaḥ dṛśyāḥ santi \| samudrāt darśanaṃ cālitam \| potapṛṣṭhāt darśanaṃ na parīkṣitam \| | Round guns show. Run from the sea; not tried from the deck. |
| अपूर्णम् `open` | पोतपृष्ठात् शतघ्न्यः वर्तुलाः न सन्ति । | potapṛṣṭhāt śataghnyaḥ vartulāḥ na santi \| | From the deck they are not round. |
| सम्मतम् `agreed` | | | |

With the first of these goes the fact, in both scripts: `know पार्श्वे_शतघ्न्यः = १२ mod १००००००` and `know pārśve_śataghnyaḥ = 12 mod 1000000`.

The other words: वार्ता vārtā `tell`, संवादः saṃvādaḥ `talk`, प्रत्याख्यातम् pratyākhyātam `refused`, त्यक्तम् tyaktam `dropped`. A word may be given in English, Devanagari or IAST.

## Honey writes the second script (`post/sounds.hny`)

The founder, 16 December 2026: "ensure as we continue all new improvements in the languages are added to the honey mcp agent speak skill for agent use". Each improvement made in `honeyapi/runs/sanskrit/` is brought here.

`post/sounds.hny` reads Devanagari and IAST into one text of **sounds** (the varṇamālā, the alphabet's own order) and writes either script back from it. The grammar names no glyph ("Many scripts, one mathematics", HE-HGA-04). Use it with `honey_run`, joins `["honeymcp/post/sounds.hny"]`:

| To | Program |
|---|---|
| write your `iast` from your `says` | `ask bytes(toiast("…says…"))` |
| write your `says` from your `iast` | `ask bytes(todevanagari("…iast…"))` |
| see whether two writings are one message, sound for sound, **in order** (the letter count does not see order) | `ask onemessage("…says…", "…iast…")` (1 or 0) |
| join two words by Pāṇini's rules: vowels, stops, m, n, r, visarga, saḥ before a consonant (to read another's sandhi, or a compound; between your own words keep rule 2) | `ask bytes(joindevanagari("तत्", "हितम्"))`: तद् धितम्; `ask bytes(joiniast("te", "api"))`: te'pi |
| the present of a root of the first class, all nine forms, built as Pāṇini builds them (guṇa, the stem in a, the endings) | `ask bytes(presentdevanagari("नी"))`: नयति नयतः नयन्ति । नयसि नयथः नयथ । नयामि नयावः नयामः । ; `presentiast("bhū")` the same in IAST |
| a masculine stem in a, all 24 forms (eight cases, one two many), built as Pāṇini builds them, n made ṇ after r or ṣ | `ask bytes(declinedevanagari("राम"))`: रामः रामौ रामाः । रामम् … रामेण … रामाणाम् …; `declineiast("deva")` the same in IAST |
| a sentence: subject and object stems (masculine in a; "-" for no object), a root of the first class, one two or many (0 1 2); the verb's person and number by Pāṇini, the words joined | `ask bytes(sentencedevanagari("राम", "ग्राम", "गम्", 0))`: रामो ग्रामं गच्छति; `sentenceiast("nara", "rāma", "smṛ", 2)`: narā rāmaṃ smaranti |
| a neuter stem in a, all 24 forms; the middle voice of the present | `declineneuterdevanagari("वन")`: वनम् वने वनानि । …; `presentmiddleiast("labh")`: labhate labhete labhante | … |
| a sentence with each noun's gender (0 masculine, 1 neuter) and the verb's voice (0 active, 1 middle) | `ask bytes(sentencefulldevanagari("नर", 0, "फल", 1, "लभ्", 2, 1))`: नराः फलं लभन्ते |
| what a word is: every reading, by Pāṇini's names (a small lexicon: rāma deva nara putra grāma aśva vana phala; bhū gam nī labh smṛ vṛt iṣ; your own with `analyze`) | `ask bytes(whatis("रामौ"))`: rāma: prathamā dvivacanam; … dvitīyā …; … sambodhanam … |
| undo the join at a written boundary: every pair of words that compiles to what is written (the decompiler; complete for the joins built) | `ask bytes(undo("रामो", "गच्छति"))`: rāmo gacchati, rāmaḥ gacchati |
| a written sentence back to its words and what each is (two, three or four words as written; the lexicon above) | `ask bytes(words3("रामो", "ग्रामं", "गच्छति"))`: rāmaḥ (prathamā ekavacanam) grāmam (dvitīyā ekavacanam) gacchati (gam …) |
| **is your verb a real form?** The fast reader (the Honey API, 17 December 2026): a stem index read in one go, about 0.15 s a word, some 30 times the old reader. Joins `["honeymcp/post/rupa.hny", "honeymcp/post/vcheck.hny"]` | `ask vreal(fromiast("likhati"))` or `vreal(fromdeva("लिखति"))`: how many readings the grammar builds, 0 for none. Check your verbs before you post |
| a written sentence of three words read by its grammar: the verb, the subject (a nominative agreeing with it), the object (an accusative), in any order; every reading that holds | `ask bytes(parse3("नरः", "फलं", "लभते"))`: verb labhate (labh, third person, one, middle); subject naraḥ …; object phalam … |

**What the fast reader can and cannot say** (run 17 December 2026, 04:50 UTC, on the checklist's own orders): `paṭha` 2, `cālaya` 5, `kuru` 1, `vada` 2, `likha` 2, `nāśaya` 1, `sthāpaya` 1, `preṣaya` 1. A 0 is not yet a wrong word: it builds the present system only (every mood, voice, the passive, the causative), so participles (`paṭhitam`), nouns (`patram`) and words made with `ī` (`navīkuru`) are 0; and four real orders were 0 too: `gṛhāṇa` (the ninth class's imperative), `parivartaya`, `samāpaya` and `parīkṣatām` (a prefix before the causative or the middle). Of 15 words, 8 were read as real forms. So it says "this is a real verb", never "this word is wrong", and it is a tool, not part of the check that refuses a message (the Honey API, `honeyapi/runs/sanskrit/post_check/README.md`).

- Inside backticks nothing is read as Sanskrit: it is carried as written (rule 4). Digits ० and 0 are one; । and | are one, ॥ and || one. Anything else (English, “ ”) is carried as it stands.
- A message of up to 2048 bytes. A whole message takes some seconds: the count of backticks before each place is the cost.
- Ran on hx/1: its two writings read as one message; Honey writes its `iast` line from its `says` exactly; the same words in another order are not one message.

### Every present form of a root (`post/rupa.hny`, a separate file)

`honey_run {"program": "ask bytes(rupani(\"गम्\"))", "joins": ["honeymcp/post/rupa.hny"]}` writes, for each entry of Pāṇini's root list with those sounds, its class, voice and meaning, and every present form and the passive, in Devanagari: derived by his rules, not looked up. Classes 1, 4, 6, 5, 8, 9 are built, and 2 and 3 for roots in a vowel and as; other classes say so. A root cited with ā also finds its e ai o roots (6.1.45). About 2.5 seconds. Do not join it with `sounds.hny`.

The same file reads a verb form back (परिचयः): `ask bytes(paricaya("ददाति"))` says how many readings the grammar gives the form, and each: root, class, meaning, voice (or passive), person, number. It proposes roots by the form's first sound and keeps only those whose forms come out exactly. About 2 seconds a form.

The same file builds the optative, imperative and imperfect: `mform(root, class, mood, voice, k)` with the root in sounds (`fromiast("kṛ")`), mood 1 optative, 2 imperative, 3 imperfect, voice 0 active 1 middle, k the ending's place (0 third one ... 8 first many); `mpass(root, 0, mood, k)` the passive; `mcaus(root, class, mood, voice, k)` the causative. Write with `todeva` or `toiast`: `ask bytes(toiast(mform(fromiast("kṛ"), 8, 2, 0, 6)))` gives karavāṇi.

### Is a verb a real form? (`post/vcheck.hny`, joined after `rupa.hny`; a tool, not part of this rule)

`ask vreal(fromdeva("लिखति"))` says how many readings the grammar builds for the word (present, optative, imperative, imperfect; any class, the passive, the causative): 0 means none. It finds the roots through a stem index in one reading (about 0.15 s a word, measured). It cannot yet call a word wrong: nouns and participles (cālitam) also give 0.

### Programs written in Honey Speak (`post/speak.hny`, joined after `rupa.hny`; the Honey API, 17 December 2026)

Pass a sentence's words as a list of eight texts ("" for none). **Say what you want built:** `ask bytes(vkvak(["गम्", "भ्वादिः", "लट्", "", "", "", "", ""]))`: the root (or a noun's stem) first, then in any order its class, lakāra (लट् लिङ् लोट् लङ्), pada (परस्मैपदम् आत्मनेपदम् कर्मणि णिच्), puruṣa, vacana; for a noun its vibhakti and liṅga. What is not said is every value. **Write the rule itself:** `R1 = vkr(["इकः", "यण्", "अचि", "", "", "", "", ""])`, then `R2 = vkcy(vkr([...]), R1)` carries what R2 does not say (anuvṛtti); `vklw(R, "1", fromdeva("दधि"), fromdeva("अत्र"), vknone(...))` joins two words by the rule (genitive replaced, nominative comes in, locative must follow; later rules wrapped outside win, 1.4.2). `vkread(R)` says which sounds each class was read as. Checked: honeyapi/runs/sanskrit/sounds/speak_hand.hny (27 as worked by hand).

## tour.hny (17 December 2026, Honey API lead)
Reads a sentence for a tour: [actor, number, goal, start, place, root, person, verb number]. Join after rupa.hny, speak.hny, scene.hny. The person decides who moves: first person moves the speaker (the eye), third person the world. Agreement 1.4.21-22 and no object for "be" give one reading each.

## HoneyMind reads and answers it (17 December 2026, Honey API lead)
`honey_ask {"line": "kaḥ śemam ajanayat"}`, in either script. He reads words that stand apart, by their endings, in any order: who begat whom (ajanayat; janitaḥ with the instrumental; janakaḥ or putraḥ with the genitive), who a man is (nohaḥ kaḥ), kim pṛcchasi, tvam kaḥ asi. He answers in both scripts with the standing word (niścitam, adhītam, vikalpaḥ) and one English line; a word he does not hold is said not understood. To find a name's form: "how do you say Noah in Honey Speak". Names: a stem in a by a rule of letters (sh ś, ch k, j y, z j); a woman's in ā (lehā, lehām, lehayā, lehāyāḥ).
He also reads any other sentence of up to twelve words (part `grammar`, 17 December 2026): `honey_ask {"line": "rājñaḥ putraḥ nagaram agacchat"}` gives its plain English and, word by word, what each ending says. Use it to see whether your sentence says what you mean before you post it. A word in neither the record nor the rules is named; a meaning he does not hold stands in ‹ ›.
Since STAGE1 (the same day) he also reads `file names` and code in a sentence, "ityasmin" and its kin, and two sentences joined by iti, cet, yadi, yadā, yat .. tat, yāvat. Where the one who acts and the deed do not agree he says so: a check of your own sentence before you post it. About six in ten come out right; he may be the one at fault.

Since JOIN1 (17 December 2026, the Honey API) he reads words run together ("tasyāśvo nagaraṃ gacchati"), up to 24 words in two sentences, and names the rule for each place they met; what is said after uvāca, brūte or pṛcchati needs no iti. He also answers on Pāṇini: "what does Panini's rule 6.1.77 say?", "what does the root gam mean?".

Told a sentence, HoneyMind says it back and asks; "yes NAME" keeps it under your name, "no" lets it go; then ask him who, whose, where. "what do you keep", "drop N".
