# Kamzík's Thai Odyssey — 80-Chapter Story Bible

> **Document Version:** 2.0  
> **Status:** Active (Canonical Narrative & Curriculum Design Bible)  
> **Owner:** Curriculum & Narrative Leads  
> **Last Audited:** 2026-11-23 (verified against `assets/story_curriculum.json` & `assets/chapters/*.json`)  
> **Content Source of Truth:** `assets/chapters/chapter_01.json` … `chapter_80.json` + `assets/story_curriculum.json`  
> **Related Docs:** [MASTER_APP_SPECIFICATION.md](MASTER_APP_SPECIFICATION.md) · [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) · [docs/DRAFT_CONTENT_PROPOSALS.md](docs/DRAFT_CONTENT_PROPOSALS.md)

---

## 0. Verified Asset Implementation Status (2026-11-23)

This document defines the **target narrative bible** across all 8 acts / 80 chapters. Verified live asset state:

| Asset / Scope | Verified Current State | Task Status |
|---|---|---|
| `assets/story_curriculum.json` | All **`320 / 320` scenes** (`80 chapters × 4 nodes`) authored with chapter-grounded Thai dialogue, translations, `czph`/`skph` phonetics, choices, and `80` journal artifacts; `populatedSceneCount == 320` and `emptySceneCount == 0` verified in `test/story_domain_test.dart` (`BUG-001` closed). | [DEVELOPMENT_BACKLOG.md](DEVELOPMENT_BACKLOG.md) (`TASK-009` `DONE`) |
| `assets/chapters/chapter_23.json` | Expanded to **`10` vocabulary words** (`w_23_0..w_23_9`; total corpus `1560`), supporting 4-node batching and dynamic distractors (`BUG-015` closed). | `TASK-016` (`DONE`) |
| Shared chapter sentences | **Zero duplicated sentence sets** across chapters (Chapters 11, 12, and 17–21 deduplicated; uniqueness gated in `test/curriculum_content_validator_test.dart`; `BUG-016` closed). | `TASK-016` (`DONE`) |
| Private-Use Area (PUA) Unicode glyphs | **`0` PUA glyphs** across all 80 chapter JSON files and `assets/story_curriculum.json`, tracked in [docs/PUA_GLYPH_REPORT.json](docs/PUA_GLYPH_REPORT.json) (`total: 0`; `BUG-011` closed). | `TASK-017` (`DONE`) |
| 8 Act biome background art assets | Procedural `WorldSceneryPainter` biome fallbacks (`renderMode: "procedural"`, empty `backgroundAsset`) validated in `StoryContentRepository.validate()` and `test/adventure_map_acts_test.dart` (`BUG-017` closed). | `TASK-018` (`DONE`) |

---

## 1. Narrative premise

### 1.1 Logline

Kamzík, a curious chamois from the Tatra mountains, arrives in Thailand carrying a travel journal and an old map whose route markings have faded. He wants to understand the country rather than merely pass through it. Local people help him make sense of daily life: how to greet someone, ask for a room, read a sign, order a meal, catch a train, seek help, and travel responsibly. Each conversation restores a small mark on the map. By the end, Kamzík has not “conquered” Thailand; he has learned enough Thai to move through the country with curiosity, respect, and independence.

### 1.2 Narrative engine

The map is not a magical checklist that rewards vocabulary points. It is a practical travel journal that Kamzík's grandfather once used. The old route contains eight faded regional markers. Each marker is restored when Kamzík completes a learning chapter and helps someone with a real, low-stakes situation.

A recurring motif connects the story: **“A place becomes familiar when you can talk to the people who live there.”** Kamzík begins by memorising isolated words. Over time he learns to interpret context, tone, script, politeness, and local knowledge.

### 1.3 Tone

Warm, lightly humorous, observant, and grounded. Comedy comes from Kamzík's curiosity and the occasional language misunderstanding, not from mocking Thai people, accents, religion, rural life, or the learner. The world is kind but not consequence-free: misunderstandings may cause a detour or a funny correction, then the player gets another chance.

### 1.4 Canon rules

- Kamzík remains a chamois; his Tatra origin is part of his identity, not a reason to portray him as culturally superior.
- NPCs are individuals with goals, work, family, and opinions. They are not quest vending machines.
- Thai NPCs use Thai as their default speech. English/Czech/Slovak translations are learner supports, not the in-world language.
- The story is contemporary and mostly location-neutral within Thailand unless a real place has been reviewed for cultural accuracy.
- The game does not claim that one NPC or one town represents all of Thailand.
- Food, temples, holidays, healthcare, and official procedures are described respectfully. Health situations are language-learning fiction, not medical advice.
- The player may fail a language choice, recover, and continue. Main story arcs converge; optional dialogue can vary.
- The story is not romantic. Affinity means rapport, trust, and remembered experiences.

---

## 2. Eight-act structure matching the live chapter order

The current bundled chapter JSON files—not the conflicting, unbundled `assets/curriculum.json`—define the following sequence. Each act occupies ten chapter IDs so the existing 80-chapter map remains stable.

| Act | Chapters | Region / biome | Narrative function | Main NPCs | Act milestone |
|---|---:|---|---|---|---|
| I. First Footsteps | 1–10 | Bangkok riverfront, arrival streets, market lanes | Arrival, basic social exchanges, food, numbers, transport, shopping, weather. Kamzík meets Mali and learns to ask rather than guess. | Mali, Dao | First map stamp and a local contact card. |
| II. The Language House | 11–20 | Northern learning house and Chiang Mai old city | The learner discovers that memorised phrases are not enough. Niran helps Kamzík understand pronouns, verbs, modifiers, grammar, and how to describe time and place. | Niran, Mali | A marked phrasebook and a calendar page. |
| III. A Home in Chiang Mai | 21–30 | Chiang Mai lanes, rental home, rooms | Kamzík learns to read Thai forms and signs, then finds a place to stay. The sequence moves from Mai Muan and alphabet work into family, house, apartment, entry hall, and living room. | Mali, Niran, landlord Khun Somchai | A homestay key tag and room map. |
| IV. The City's Rhythm | 31–40 | Kitchen, local market, festival street, city centre | He makes the home functional, joins local activities, learns weather and clothing language, and becomes more comfortable in the city. | Mali, Dao, Lek | A market menu and festival cloth swatch. |
| V. Southbound, Then a Detour | 41–50 | Southern travel route, station, airport, port, clinic | Food and culture broaden into travel. A minor health incident interrupts the planned island trip; Kamzík uses body and health vocabulary to ask for help and understand care. | Preecha, Dr Kanya, Mali | Ticket bundle and a clinic information card. |
| VI. Living Alongside Nature | 51–60 | Coastal town, wildlife reserve, working community | Kamzík learns more about transport hubs, health vocabulary, animals, insects, birds, and occupations. He helps a local naturalist record observations. | Boonmee, Dr Kanya, Preecha | Wildlife observation page and occupation cards. |
| VII. A Life on the Move | 61–70 | School, post office, bank, office, provincial road | He learns how people study and work, how to handle everyday institutions, how to discuss measurements, and how to understand vehicles safely. | Anong, Lek, Preecha | A practical document folder and road checklist. |
| VIII. The Thai Atlas | 71–80 | Open road, mountain and river viewpoints, provincial map, temple grounds | Geography becomes personal: Kamzík can now orient himself, learn about provinces and holidays, and visit a temple respectfully with a local guide. He restores the map's final marker. | Mali, Niran, Phra Arun, Boonmee | Completed atlas, final journal spread, and a farewell scene. |

**Story continuity note:** The actual live chapters have the exact topic sequence documented below. The act titles are a narrative grouping of those topics, not a replacement curriculum.

---

## 3. Recurring NPC bible

The NPC roster is intentionally compact. Recurring characters let players recognise voice, register, and relationship context. A new face may appear in a chapter, but the main cast should recur across acts.

### 3.1 Mali — มะลิ (Mali)

- **Role:** Homestay host and practical local guide; first recurring contact.
- **Personality:** Warm, capable, curious, and direct without being rude. Has a busy life beyond helping Kamzík.
- **Speech:** Friendly polite Thai. For the teaching voice, use a consistent conventional female pattern: `ค่ะ` for statements/replies and `คะ` for many questions. Let her occasionally speak casually once the relationship is established, but label this clearly.
- **Teaching purpose:** Greetings, everyday questions, numbers, food, housing, and practical requests.
- **Associated chapters:** 1–10, 24–30, 34–35, 39–40, 44–48, 49, 80.
- **Affinity memories:** Remembers Kamzík's first greeting, the room he chose, and the meal he learned to order.
- **Avoid:** Making her a tour-guide stereotype who knows everything or exists only to help the protagonist.

### 3.2 Niran — นิรันดร์ (Niran)

- **Role:** Patient language teacher and owner of a small community learning room.
- **Personality:** Precise, gently humorous, fascinated by script and sound. Enjoys explaining why a word is pronounced the way it is.
- **Speech:** Calm standard Thai; for the teaching voice, use a consistent conventional male `ครับ` pattern. Questions should be clear and not overloaded with idioms.
- **Teaching purpose:** Numbers, pronouns, verbs, adjectives, connectors, adverbs, Mai Muan, consonants, vowels, and tone logic.
- **Associated chapters:** 11–23, 24–26, 75–77, 80.
- **Affinity memories:** Offers optional “sound workshop” scenes and remembers which contrasts the learner practised.
- **Avoid:** Explaining every rule as an absolute rule. Always show the relevant syllable conditions.

### 3.3 Dao — ดาว (Dao)

- **Role:** Market vendor and neighbourhood organiser.
- **Personality:** Energetic, observant, playful, and commercially sharp. She likes teaching useful phrases when the market is quiet.
- **Speech:** Friendly everyday Thai; uses polite forms in customer interactions. Do not caricature a “market accent”.
- **Teaching purpose:** Food, colours, shopping, prices, fruit, vegetables, restaurant exchanges, and quantities.
- **Associated chapters:** 3, 5, 9, 19, 42–46, 69–70.
- **Affinity memories:** A saved menu, fruit stall recommendation, or price label.

### 3.4 Preecha — ปรีชา (Preecha)

- **Role:** Driver, travel helper, and later a careful motorcycle mechanic.
- **Personality:** Practical, unhurried, safety-minded, enjoys maps and fixing everyday problems.
- **Speech:** Clear polite male convention for teaching (`ครับ`); concise vocabulary around transport and vehicles.
- **Teaching purpose:** Transport, directions, travel, railway/airport/port context, measurement, car parts, and motorcycle terminology.
- **Associated chapters:** 7, 34, 49–52, 70–74, 77–78.
- **Affinity memories:** A route note, train/boat ticket, or workshop checklist.
- **Safety note:** Vehicle scenes are vocabulary and safety-awareness exercises. Do not ask the player to perform risky repairs or unsafe riding actions.

### 3.5 Dr Kanya — กัญญา (Kanya)

- **Role:** Clinician in the coastal-town clinic/hospital.
- **Personality:** Professional, calm, considerate, and good at asking simple, structured questions.
- **Speech:** Clear clinical-but-accessible Thai; standard polite style. Avoid dense specialist terms unless the chapter teaches them.
- **Teaching purpose:** Body, symptoms, diseases, hospital departments, consultation, and medicine vocabulary.
- **Associated chapters:** 53–60.
- **Affinity memories:** A plain-language clinic phrase card or a “how to explain symptoms” journal page.
- **Safety note:** The narrative does not diagnose the player or recommend a medicine. Real health decisions must be handled by qualified clinicians.

### 3.6 Khun Anong — คุณอนงค์ (Anong)

- **Role:** Government-office clerk who helps visitors understand forms and everyday procedures.
- **Personality:** Organised, patient, quietly funny, values preparation and clear information.
- **Speech:** Formal polite register with structured questions and respectful address forms.
- **Teaching purpose:** Post office, bank, office, authorities, forms, names, dates, measurements, and practical administration.
- **Associated chapters:** 64–70.
- **Affinity memories:** Document checklist, numbered ticket, or office vocabulary card.
- **Avoid:** Portraying officials as corrupt, threatening, or interchangeable.

### 3.7 Lek — เล็ก (Lek)

- **Role:** Local student and hobby-club organiser.
- **Personality:** Curious, upbeat, sometimes impatient, genuinely interested in Kamzík's Tatra background.
- **Speech:** Natural friendly Thai. Use simpler utterances for beginner scenes and introduce casual language as optional exposure.
- **Teaching purpose:** School, hobbies, sport, music, and social invitations.
- **Associated chapters:** 36–38, 65–66.
- **Affinity memories:** A sports score, music event ticket, or small postcard.

### 3.8 Boonmee — บุญมี (Boonmee)

- **Role:** Wildlife volunteer / local naturalist.
- **Personality:** Patient, observant, careful with animals and habitats.
- **Speech:** Friendly, measured, standard polite Thai.
- **Teaching purpose:** Reptiles, mammals, insects, birds, occupations, and geography vocabulary.
- **Associated chapters:** 61–64, 75–78.
- **Affinity memories:** Wildlife observation card or map annotation.

### 3.9 Phra Arun — พระอรุณ (Phra Arun)

- **Role:** Monk who appears as a respectful temple host/guide during the final act.
- **Personality:** Calm, thoughtful, concise. He answers questions when appropriate and does not become a fantasy quest-giver.
- **Speech:** Respectful, clear, context-sensitive. Use suitable honorific and religious vocabulary only where the content has been checked.
- **Teaching purpose:** Religion and temple vocabulary, respectful questions, visitor etiquette, and cultural context.
- **Associated chapters:** 79–80.
- **Avoid:** Jokes about robes, rituals, beliefs, or religious practice. Do not imply that every Thai person shares one religion.

---

## 4. Chapter-by-chapter story map

Each row gives the scene premise for that specific chapter. The four learning nodes retain the contract in the Master Specification: (0) hook/discovery, (1) decoding, (2) writing/sentence construction, (3) listening/dialogue resolution. Node-specific dialogue and exercise IDs belong in `story_curriculum.json`.

| Ch. | Actual chapter topic | Act / principal NPC | Story beat and language use | Journal artifact |
|---:|---|---|---|---|
| 01 | Greetings | I / Mali | Kamzík arrives and introduces himself; learns greetings, thanks, apologies, and polite acknowledgement. | First greeting card |
| 02 | Numbers 0–20 | I / Mali | He counts luggage and pays a small fare; number recognition prevents a simple mix-up. | Numbered luggage tag |
| 03 | Colours | I / Dao | Dao asks him to identify a bag and choose a coloured item. | Colour palette swatch |
| 04 | Family | I / Mali | A family photo prompts introductions and basic family words. | Family-photo caption |
| 05 | Food and drink | I / Dao | Kamzík orders a simple meal and drink, then confirms what he received. | First meal menu |
| 06 | Time and days | I / Mali | He arranges a meeting and learns to understand the day/time. | Appointment note |
| 07 | Transport | I / Preecha | He chooses a way across town and asks where to go. | Transport ticket |
| 08 | Body | I / Kanya (brief cameo) | A small scrape introduces basic body vocabulary without a medical crisis. | Body vocabulary sketch |
| 09 | Shopping | I / Dao | He compares items, asks a price, and completes a purchase. | Market receipt |
| 10 | Nature and weather | I / Boonmee (cameo) | A sudden shower changes the route; he learns simple weather and nature words. | Weather stamp |
| 11 | Numbers | II / Niran | Counting becomes more precise: totals, larger quantities, and number patterns. | Counting worksheet |
| 12 | Pronouns | II / Niran | Kamzík practises who is speaking and who is being addressed in a group conversation. | Pronoun cue card |
| 13 | Verbs I | II / Niran | He narrates a simple daily routine using the first core verb set. | Daily routine strip |
| 14 | Verbs II | II / Niran | A small errand requires choosing the right action verb. | Errand checklist |
| 15 | Adjectives I | II / Niran | Kamzík describes objects and places precisely instead of saying only “good”. | Description cards |
| 16 | Adjectives II | II / Niran | He compares two places and chooses appropriate descriptive language. | Comparison card |
| 17 | Conjunctions and prepositions | II / Niran | A route instruction depends on “and”, “but”, “from”, “in”, “on”, and “under”. | Route sketch |
| 18 | Adverbs | II / Niran | He follows directions using “here”, “there”, “outside”, “behind”, and related location words. | Direction note |
| 19 | Colours II | II / Dao | Subtle colour shades help distinguish two similar packages at the market. | Colour-label strip |
| 20 | Time II | II / Mali | A schedule is misunderstood; Kamzík repairs it by confirming exact times. | Timetable fragment |
| 21 | Words with Mai Muan (ใ) | III / Niran | A word-family workshop teaches the limited Mai Muan set and words such as ใกล้. | ใ word-family bookmark |
| 22 | Alphabet consonants | III / Niran | Kamzík learns to identify consonant forms on a street sign and sort them by class. | Consonant-class chart |
| 23 | Alphabet vowels | III / Niran | A vowel workshop expands the two-word chapter into a reviewed set of vowel-pattern examples. | Vowel-pattern wheel |
| 24 | Calendar | III / Mali | The host and Kamzík choose a date for the rental and a local event. | Calendar page |
| 25 | Zodiac | III / Mali | A friendly conversation about birth-year/zodiac vocabulary; optional cultural context, not fortune-telling. | Zodiac postcard |
| 26 | Family / kinship | III / Mali | Kamzík meets more of the host's family and practises appropriate kinship terms. | Family relationship tree |
| 27 | House | III / Khun Somchai, Mali | He views a house and asks about roof, windows, and basic features. | House viewing checklist |
| 28 | Apartment | III / Khun Somchai | He compares an apartment with the house and asks about facilities. | Apartment comparison card |
| 29 | Entry hall | III / Mali | He learns where to leave shoes, keys, and everyday items. | Entry-hall label |
| 30 | Living room | III / Mali | He identifies living-room objects and asks where things belong. | Living-room sketch |
| 31 | Kitchen | III / Mali, Dao | He learns kitchen objects and helps prepare a simple meal. | Kitchen vocabulary card |
| 32 | Bedroom | III / Mali | He arranges the bedroom and asks about furniture. | Bedroom floor plan |
| 33 | Bathroom | III / Mali | He learns facilities and how to ask for something missing. | Bathroom sign card |
| 34 | Cleaning | III / Mali | A cleaning day requires naming tools, surfaces, and tasks. | Cleaning checklist |
| 35 | Packaging | III / Mali | Kamzík packs his belongings and labels containers before a short move. | Packing label set |
| 36 | Hobbies | IV / Lek | Lek invites him to a community hobby group; Kamzík explains what he enjoys. | Hobby club ticket |
| 37 | Sport | IV / Lek | A friendly sport session teaches equipment, actions, and participation phrases. | Score card |
| 38 | Musical instruments | IV / Lek | The group prepares a small music event; Kamzík identifies instruments. | Music event programme |
| 39 | Weather | IV / Mali | A weather change affects market plans and clothing choices. | Forecast note |
| 40 | Clothes | IV / Dao | He shops for clothes suitable for the weather and occasion. | Clothing tag |
| 41 | Traditional Thai costume | IV / Mali | A cultural event introduces traditional dress in a respectful, explanatory scene. | Costume illustration |
| 42 | Fruit | IV / Dao | He recognises fruit at the market and asks which one is ripe. | Fruit market list |
| 43 | Vegetables | IV / Dao | He chooses vegetables for a shared meal. | Vegetable basket card |
| 44 | Restaurant I | IV / Dao | He enters a restaurant and orders a meal politely. | Restaurant order slip |
| 45 | Restaurant II | IV / Dao | He asks about ingredients and clarifies an order. | Menu annotation |
| 46 | Shopping / business | IV / Dao | A market purchase involves quantities, price, and a polite correction. | Market receipt v2 |
| 47 | Theatre / cinema | IV / Lek | He buys a ticket and discusses a show with Lek. | Cinema ticket |
| 48 | City | IV / Mali | He follows a city map and identifies public places. | City map stamp |
| 49 | Travel | V / Preecha | He plans a southern trip, asks about destination and travel method. | Travel plan |
| 50 | Railway | V / Preecha | At the station, he confirms platform, departure time, and ticket details. | Train ticket |
| 51 | Airport | V / Preecha | A flight plan requires understanding check-in and destination vocabulary. | Boarding-pass replica |
| 52 | Port | V / Preecha | He reaches the coast and asks about the boat/port. | Ferry stub |
| 53 | Body — head and eye | V / Kanya | A minor discomfort introduces head/eye vocabulary. | Symptom sketch |
| 54 | Body — limbs and organs | V / Kanya | The clinician asks where it hurts; Kamzík identifies the body area. | Body-part label sheet |
| 55 | Skeleton | V / Kanya | An educational poster introduces bones and basic structure. | Skeleton diagram |
| 56 | Hospital | V / Kanya | Kamzík visits the hospital for a health concern and asks where to go. | Hospital information card |
| 57 | Diseases | V / Kanya | He learns to recognise disease names without self-diagnosing. | Health vocabulary card |
| 58 | Symptoms | V / Kanya | He explains symptoms and answers short, clear questions. | Symptom phrase card |
| 59 | Doctor's office | V / Kanya | A consultation dialogue practises describing symptoms and understanding instructions. | Appointment note |
| 60 | Medicines | V / Kanya | He learns medicine/package vocabulary and asks the clinician to explain instructions. | Medicine-label reading card |
| 61 | Reptiles and mammals | VI / Boonmee | A wildlife observation walk identifies animals from a distance. | Wildlife field note |
| 62 | Insects | VI / Boonmee | He learns insect names and follows a “look, don't disturb” instruction. | Insect observation sheet |
| 63 | Birds and mammals | VI / Boonmee | A local nature volunteer identifies birds and mammals in the reserve. | Bird checklist |
| 64 | Occupations / professions | VI / Boonmee, Anong | He meets people who care for the reserve and practises asking about their jobs. | Occupation profile cards |
| 65 | School | VII / Lek | Lek shows him a school/community language event and school objects. | School event flyer |
| 66 | Post office | VII / Anong | He prepares and sends a postcard home. | Postage receipt |
| 67 | Bank | VII / Anong | He asks about a basic bank service and understands a queue ticket. | Numbered bank ticket |
| 68 | Office | VII / Anong | He visits an office and follows a simple workplace conversation. | Office visitor pass |
| 69 | Authorities | VII / Anong | He learns how to ask which counter or document is needed. | Document checklist |
| 70 | Measures / weights | VII / Dao, Anong | He understands weights, sizes, units, and quantities while shopping and filling a form. | Measurement cheat sheet |
| 71 | Car — inside | VII / Preecha | He identifies interior components during a safe, stationary vocabulary lesson. | Dashboard label card |
| 72 | Car — outside | VII / Preecha | He identifies external vehicle parts and describes a visible issue. | Vehicle inspection sketch |
| 73 | Car — engine | VII / Preecha | A mechanic explains engine vocabulary while the vehicle remains safely parked. | Engine vocabulary diagram |
| 74 | Bike / motorcycle | VII / Preecha | Kamzík learns bike/motorcycle parts and essential safety vocabulary before a road trip. | Motorcycle safety checklist |
| 75 | Geography | VIII / Boonmee | He reads a map and learns broad geographic terms. | Map legend |
| 76 | World — continents and seas | VIII / Niran | He compares Thailand's location with places in the world and his Tatra home. | World map annotation |
| 77 | Mountains, rivers, cardinal directions | VIII / Boonmee | A mountain viewpoint connects his Tatra background with Thai geography and directions. | Compass rose |
| 78 | Thai provinces | VIII / Mali, Boonmee | He traces the route across provinces and restores the map's location markers. | Province map stamp set |
| 79 | Thai national holidays | VIII / Mali | He learns about selected holidays through a local calendar and invitation. | Holiday calendar card |
| 80 | Religion | VIII / Phra Arun, Mali | A respectful temple visit closes the journey; Kamzík asks appropriate questions and reflects on what he learned. | Final journal spread |

---

## 5. Dialogue writing and Thai speech conventions

### 5.1 Dialogue format

Every sample scene has two layers:

- **Story layer:** speaker, immediate goal, emotion, and scene consequence.
- **Learning layer:** the Thai sentence, pronunciation aid, translation, target words/grammar, and one meaningful response task.

A dialogue line in the eventual JSON should include `id`, `sceneId`, `turnIndex`, `speakerId`, `thai`, `czph`, `skph`, `cz`, `sk`, `en`, `intent`, `learningTargetIds`, and optional `audioKey`.

Phonetic renderings below are **editorial drafts** using a tone-aware learner notation. The archive's `czph` and `skph` conventions should be inspected and normalised before production. A native Thai editor must approve Thai spelling, naturalness, tone transcription, and the translation pair. Do not bulk-copy the romanisation in this bible into both locale fields without review.

### 5.2 Sample scene A — Chapter 1: First greeting

**Location:** Arrival walkway beside the river.  
**NPC:** Mali.  
**Objective:** Greet Mali, give a name, and respond politely.  
**Story beat:** Kamzík is lost but makes a good first impression by speaking instead of pointing at the map.

| Turn | Speaker | Thai | Draft phonetic cue | Czech | Slovak | English |
|---:|---|---|---|---|---|---|
| 1 | Kamzík | สวัสดีครับ ผมชื่อคามซิกครับ | sa-wat-dii khráp, phǒm chʉ̂ʉ Kham-sik khráp | Dobrý den, jmenuji se Kamzík. | Dobrý deň, volám sa Kamzík. | Hello, my name is Kamzík. |
| 2 | Mali | ยินดีที่ได้รู้จักค่ะ ฉันชื่อมะลิ | yin-dii thîi dâi rúu-jàk khâ, chǎn chʉ̂ʉ Mali | Těší mě, jmenuji se Mali. | Teší ma, volám sa Mali. | Nice to meet you. My name is Mali. |
| 3 | Kamzík | ผมกำลังหาที่พักครับ | phǒm kam-lang hǎa thîi-phák khráp | Hledám ubytování. | Hľadám ubytovanie. | I am looking for accommodation. |
| 4 | Mali | คุณมีแผนที่ไหมคะ | khun mii phǎen-thîi mái khá | Máte mapu? | Máte mapu? | Do you have a map? |
| 5 | Kamzík | มีครับ ขอบคุณครับ | mii khráp, khòp-khun khráp | Ano, děkuji. | Áno, ďakujem. | Yes, thank you. |

**Choice / teaching point**

The player hears Mali ask `คุณมีแผนที่ไหมคะ` and chooses an appropriate reply. The correct reply is not a random translation: `มีครับ` confirms possession (“I do”). The feedback highlights that the polite particle belongs to the speaker's utterance and that `คะ` is the question form used by this NPC voice profile.

**Optional response variation**

A player setting for a different speech style can display an alternate suitable response. Do not imply that the player must speak with a gendered identity to complete the scene.

### 5.3 Sample scene B — Chapters 27–30: Viewing a home

**Location:** A Chiang Mai rental home.  
**NPCs:** Mali and landlord Khun Somchai (คุณสมชาย).  
**Objective:** Ask about rooms and understand the location of items.  
**Story beat:** Kamzík wants a calm place to stay. He learns to ask specific questions rather than assuming a room's purpose.

| Turn | Speaker | Thai | Draft phonetic cue | Czech | Slovak | English |
|---:|---|---|---|---|---|---|
| 1 | Mali | บ้านหลังนี้มีห้องนอนกี่ห้องคะ | bâan lǎng níi mii hɔ̂ng-nɔɔn gìi hɔ̂ng khá | Kolik má tento dům ložnic? | Koľko má tento dom spální? | How many bedrooms does this house have? |
| 2 | Somchai | มีสองห้องนอนครับ | mii sɔ̌ɔng hɔ̂ng-nɔɔn khráp | Má dvě ložnice. | Má dve spálne. | It has two bedrooms. |
| 3 | Kamzík | ห้องนั่งเล่นอยู่ตรงไหนครับ | hɔ̂ng-nâng-lên yùu dtrong-nǎi khráp | Kde je obývací pokoj? | Kde je obývačka? | Where is the living room? |
| 4 | Mali | อยู่ข้างหน้าค่ะ ห้องครัวอยู่ข้างหลัง | yùu khâang-nâa khâ, hɔ̂ng-khrua yùu khâang-lǎng | Je vpředu. Kuchyň je vzadu. | Je vpredu. Kuchyňa je vzadu. | It is at the front. The kitchen is at the back. |
| 5 | Kamzík | ห้องน้ำอยู่ที่ไหนครับ | hɔ̂ng-nám yùu thîi-nǎi khráp | Kde je koupelna? | Kde je kúpeľňa? | Where is the bathroom? |
| 6 | Mali | อยู่ข้างนอกค่ะ | yùu khâang-nɔ̂ɔk khâ | Je venku. | Je vonku. | It is outside. |

**Choice / teaching point**

The map view highlights the front and rear of the house. The player matches `ข้างหน้า` with front and `ข้างหลัง` with back, then listens to the full sentence. A later node asks the player to arrange the reviewed sentence segments. The scene should use the corrected Thai `ห้องนั่งเล่น`; never reintroduce the corrupted chapter 30 spelling.

### 5.4 Sample scene C — Chapters 56–60: At the hospital

**Location:** Hospital reception / clinic corridor in a southern coastal town.  
**NPC:** Dr Kanya.  
**Objective:** Explain a simple symptom and understand a request to see a clinician.  
**Story beat:** Kamzík feels unwell during his trip. Mali helps him reach the hospital. The dialogue models concise communication, not diagnosis.

| Turn | Speaker | Thai | Draft phonetic cue | Czech | Slovak | English |
|---:|---|---|---|---|---|---|
| 1 | Kanya | สวัสดีค่ะ คุณไม่สบายหรือคะ | sa-wat-dii khâ, khun mâi sà-baai rǔe khá | Dobrý den. Není vám dobře? | Dobrý deň. Nie je vám dobre? | Hello. Are you feeling unwell? |
| 2 | Kamzík | ผมไม่สบายครับ | phǒm mâi sà-baai khráp | Není mi dobře. | Nie je mi dobre. | I am not feeling well. |
| 3 | Kanya | คุณมีไข้ไหมคะ | khun mii khâi mái khá | Máte horečku? | Máte horúčku? | Do you have a fever? |
| 4 | Kamzík | ผมมีไข้และปวดท้องครับ | phǒm mii khâi lɛ́ bpùat-thɔ́ɔng khráp | Mám horečku a bolí mě břicho. | Mám horúčku a bolí ma brucho. | I have a fever and a stomachache. |
| 5 | Kanya | เชิญพบคุณหมอทางนี้ค่ะ | chəən phóp khun-mɔ̌ɔ thaang níi khâ | Prosím, pojďte za lékařem tudy. | Prosím, poďte za lekárom tadiaľto. | Please see the doctor this way. |

**Choice / teaching point**

The learner chooses which response best communicates a fever and stomachache. Feedback explicitly distinguishes `มีไข้` (“have a fever”) from other symptom phrases in the current chapter. The scene never recommends a medicine, supplies a diagnosis, or gates progress on medical knowledge beyond the vocabulary being taught.

### 5.5 Sample scene D — Chapter 21: Mai Muan tone trap

**Location:** Niran's script workshop.  
**NPC:** Niran.  
**Objective:** Distinguish a genuine word by sound and meaning.  
**Story beat:** Niran draws two roads on a board. One is close; one is far. Kamzík must choose the sign that describes the nearby route.

**Target context:** Niran asks which road is near.

| Item | Thai | Draft tone cue | Meaning |
|---|---|---|---|
| Correct target | ใกล้ | `glâi` (falling) | near |
| Distractor | ไกล | `glai` (mid) | far |

**Dialogue**

| Turn | Speaker | Thai | Draft phonetic cue | Czech | Slovak | English |
|---:|---|---|---|---|---|---|
| 1 | Niran | ถนนเส้นไหนอยู่ใกล้ครับ | thà-nǒn sên nǎi yùu glâi khráp | Která cesta je blízko? | Ktorá cesta je blízko? | Which road is nearby? |
| 2 | Kamzík | เส้นนี้อยู่ใกล้ครับ | sên níi yùu glâi khráp | Tato cesta je blízko. | Táto cesta je blízko. | This road is nearby. |
| 3 | Niran | ถูกต้องครับ ใกล้กับไกลออกเสียงต่างกัน | thùuk-dtɔ̂ɔng khráp, glâi gàp glai ɔ̀ɔk-sǐang dtàang-gan | Správně. „Blízko“ a „daleko“ se vyslovují odlišně. | Správne. „Blízko“ a „ďaleko“ sa vyslovujú odlišne. | Correct. “Near” and “far” sound different. |

**Tone-trap interaction**

Play the same sentence twice at normal speed, then once slowly. The learner selects `ใกล้` or `ไกล`. If incorrect, the board moves the road marker to the wrong distance and shows the meaning contrast. The player can replay and retry. Do not subtract affinity or close the chapter.

### 5.6 Sample scene E — Chapter 2 / sound workshop: มา, ม้า, หมา

This contrast is ideal for a short listening activity because the forms are recognisable in context and demonstrate three different meanings.

| Thai | Tone | Meaning | Scene cue |
|---|---|---|---|
| มา | mid | come | A person is coming. |
| ม้า | high | horse | A horse is pictured. |
| หมา | rising | dog | A dog is pictured. |

The player hears a short phrase such as `หมามาแล้ว` (“The dog has arrived”) and selects the word `หมา` from the sound/meaning context. Explain that the initial spelling and tone rules matter; do not claim that a tone mark alone explains all three words.

### 5.7 Sample scene F — Chapter 74: Motorcycle workshop

**Location:** Preecha's stationary workshop.  
**NPC:** Preecha.  
**Objective:** Identify a motorcycle part and understand a safety-oriented statement.

| Turn | Speaker | Thai | Draft phonetic cue | Czech | Slovak | English |
|---:|---|---|---|---|---|---|
| 1 | Preecha | มอเตอร์ไซค์ของคุณมีปัญหาอะไรครับ | mɔɔ-dtəə-sai khɔ̌ɔng khun mii bpan-hǎa à-rai khráp | Jaký problém má vaše motorka? | Aký problém má vaša motorka? | What problem does your motorcycle have? |
| 2 | Kamzík | ยางรถรั่วครับ | yaang rót rûa khráp | Pneumatika je děravá. | Pneumatika je deravá. | The tyre is punctured. |
| 3 | Preecha | เราต้องตรวจยางก่อนออกเดินทางครับ | rao dtɔ̂ng dtrùat yaang kɔ̀ɔn ɔ̀ɔk dəən-thaang khráp | Před jízdou musíme zkontrolovat pneumatiku. | Pred jazdou musíme skontrolovať pneumatiku. | We should check the tyre before travelling. |

The interaction is a stationary vocabulary exercise with a visual part label. It must not invite learners to ride, start an unsafe vehicle, or improvise a mechanical repair.

---

## 6. Four-node story pacing template

This template gives every chapter a narrative beginning, development, application, and resolution. Exact line/question IDs are stored in the JSON content pack.

### Node 0 — Meet & Discover

- **Open:** 1–2 short lines establishing the location and the NPC's need.
- **Action:** NPC asks Kamzík to identify, find, or name something related to the chapter.
- **Learning:** Introduce the chapter's assigned vocabulary batch, audio, matching, and one context check.
- **Close:** Kamzík makes a first attempt. A small flag records the meeting or objective.

### Node 1 — Decode the World

- **Open:** NPC gives a sign, menu, list, label, map, note, or visual clue.
- **Action:** Learner decodes a Thai word/syllable or selects the correct script item.
- **Learning:** Syllable Lego, X-Ray, consonant/vowel/tone game when relevant.
- **Close:** Kamzík successfully interprets the clue and advances the practical objective.

### Node 2 — Make It Yours

- **Open:** NPC asks Kamzík to write, assemble, label, or send a short message.
- **Action:** The player uses a real chapter sentence and reviewed segments.
- **Learning:** Sentence bank, tracing (only when a meaningful character target exists), and sentence audio.
- **Close:** NPC confirms that the message is understandable; grammar feedback is concise.

### Node 3 — Speak & Resolve

- **Open:** The NPC conversation now requires the vocabulary taught in Nodes 0–2.
- **Action:** Multi-turn exchange with listening and a context choice.
- **Learning:** Tone trap, polite particle/register choice, listening comprehension, final response.
- **Close:** Resolve the situation, grant story progress, and optionally unlock a journal artifact.

### Small chapters and chapters with sparse data

If a chapter has fewer than four eligible vocabulary items, do not duplicate them silently to make the queue look full. The content validator should flag the chapter. During development, the node may use earlier mastered words or sentence content as review, but it must label those items as review and preserve correct SRS identity. Chapter 23 requires a curated data expansion before release.

---

## 7. Affinity and branching narrative

NPC rapport should give a feeling of continuity without creating a second mandatory grind.

**Rapport changes**

- +1 to +3 for respectful, context-appropriate optional interactions.
- No affinity penalty for a language error, a retry, a request for clarification, or using another valid particle variant.
- One event ID can award affinity only once; reopening a scene must not farm points.
- Cap each NPC score at 100.

**Branch design**

Use “small branch, same destination” for the main path. The player can be shy, curious, humorous, or direct; a later line may vary, but all required learning objectives remain reachable. Larger branches are optional side scenes, not alternate curriculum orders.

**Examples**

- Mali remembers whether Kamzík preferred the front or rear bedroom, changing a later greeting.
- Dao remembers a food order and asks whether Kamzík wants to try a different fruit.
- Niran remembers that the player practised the `ใกล้/ไกล` contrast and offers a new example.
- Preecha remembers the player's interest in motorcycles and gives a safety checklist in Chapter 74.
- Kanya remembers the earlier hospital visit and greets Kamzík politely, without storing any real user health information.

---

## 8. Journal artifact design

The journal should feel like a travel notebook, not a loot inventory. Each artifact has one language-learning purpose.

| Artifact family | Example | Revision function |
|---|---|---|
| Conversation cards | First greeting, ordering food, asking for directions | Replay useful complete phrases. |
| Labels and maps | Room map, market label, city map | Read Thai nouns and spatial terms. |
| Tickets and receipts | Train ticket, ferry stub, market receipt | Read dates, times, numbers, quantities. |
| Forms and checklists | Rental checklist, office documents, cleaning list | Review practical vocabulary and commands. |
| Reference sheets | Tone contrast, vowel patterns, body map | Retrieve a language rule or sound contrast. |
| Cultural notes | Costume programme, holiday card, temple vocabulary | Connect words to respectful context. |

Every artifact should include a “Practise these phrases” action that routes to the relevant word/sentence IDs without creating duplicate copies of their SRS data.

---

## 9. Narrative data production workflow

1. Extract the actual chapter vocabulary/sentences and identify the chapter's learning target.
2. Draft a scene premise that requires that target; reject any scene where the chapter words could be removed without changing the dialogue.
3. Draft short Thai lines using only known vocabulary where practical; allow a small number of new function words if clearly explained.
4. Ask a Thai language reviewer to check naturalness, grammar, register, Thai spelling, tone, and segmentation.
5. Prepare separate Czech, Slovak, and English translations; do not mechanically translate Czech into Slovak.
6. Have a second reviewer check `czph` and `skph` consistency with the project's chosen scheme.
7. Create stable line, scene, question, choice, and artifact IDs.
8. Run the story JSON validator and ensure all target IDs exist.
9. Test the scene in all four UI languages and with phonetics enabled/disabled.
10. Record reviewer/version metadata so later content edits remain traceable.

**Quality rule:** an LLM may draft dialogue and propose distractors, but a native or qualified Thai reviewer must approve all learner-facing Thai and phonetic material before release.
