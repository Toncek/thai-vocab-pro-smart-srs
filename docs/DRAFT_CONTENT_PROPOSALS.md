# Draft Content Proposals (Task T02)

**Document:** `docs/DRAFT_CONTENT_PROPOSALS.md`  
**Status:** DRAFT / NOT RELEASE-APPROVED — PENDING QUALIFIED THAI EDITORIAL REVIEW  
**Date:** 11 November 2026  

Per project instructions and [DEVELOPMENT_BACKLOG.md](../DEVELOPMENT_BACKLOG.md) (`TASK-009`, `TASK-016`), all LLM-generated Thai content is strictly marked as **draft proposal only**. Under no circumstances should this content be marked as production-ready without sign-off from a qualified native Thai linguist/reviewer.

---

## 1. Chapter 23 Vowel Mini-Curriculum Expansion Proposal

### Context
Chapter 23 (`Abeceda - samohlásky` / `Alphabet - vowels`) currently contains only 2 vocabulary words:
- `w_23_0`: `อักขระ` (alphabet)
- `w_23_1`: `สระ` (vowels)

Because the chapter has only 2 items, the 4-node lesson partition cannot form standard batches without duplication or empty queues.

### Proposed Vowel Pattern Set (Consonant + Vowel Demonstrators)
To demonstrate the fundamental vowel positions around the neutral mid-consonant `ก` (k) or common consonants:

| ID | Thai | Pattern / Note | CZ | SK | EN | Transcribed (`czph`/`skph`) | Status |
|---|---|---|---|---|---|---|---|
| `w_23_2_draft` | กา | Long vowel after consonant (-า) | vrána / čajová konvice | vrana / čajník | crow / kettle | ká | Draft |
| `w_23_3_draft` | กิ | Short vowel above consonant (-ิ) | chování / čin | správanie / čin | act / deed | ki | Draft |
| `w_23_4_draft` | กี | Long vowel above consonant (-ี) | sportovní / kopyto | športový / kopyto | sports / hoof | kí | Draft |
| `w_23_5_draft` | กุ | Short vowel below consonant (-ุ) | vymyšlený / klenba | vymyslený / klenba | fabricate / vault | ku | Draft |
| `w_23_6_draft` | กู | Long vowel below consonant (-ู) | já (staré/neformální) | ja (staré/neformálne) | I (archaic/informal) | kú | Draft |
| `w_23_7_draft` | เก | Long vowel in front of consonant (เ-) | podvodný / chromý | podvodný / chromý | lame / out of line | ké | Draft |
| `w_23_8_draft` | แก | Long vowel in front of consonant (แ-) | ty / on (neformální) | ty / on (neformálne) | you / he (informal) | kǽ / ké | Draft |
| `w_23_9_draft` | โก | Long vowel in front of consonant (โ-) | velký / vzrůst | veľký / vzrast | grand / overgrown | kó | Draft |

*Recommendation:* Retain current baseline JSON until reviewed by a Thai native speaker to ensure appropriate vocabulary choices and syllable breakdowns.

---

## 2. Chapters 11, 12, 17–21 Replacement Sentence Proposals

Currently, Chapters 11, 12, 17, 18, 19, 20, and 21 duplicate the exact same 5 generic boilerplate sentences (`คำนี้แปลว่าอะไรครับ`, `ฉันกำลังเรียนภาษาไทยค่ะ`, etc.). Below are draft proposals utilizing vocabulary from each chapter.

### Chapter 11 (Numbers — Číslice)
1. `s_11_0_draft`: ขอสองอันครับ (Two pieces, please.)
   - CZ: Dva kusy, prosím. | SK: Dva kusy, prosím. | EN: Two pieces, please.
2. `s_11_1_draft`: ทั้งหมดเท่าไหร่ครับ (How much is the total?)
   - CZ: Kolik je to celkem? | SK: Koľko je to spolu? | EN: How much is it in total?
3. `s_11_2_draft`: มีห้าคนครับ (There are five people.)
   - CZ: Je nás pět lidí. | SK: Je nás päť ľudí. | EN: There are five people.
4. `s_11_3_draft`: นับหนึ่งถึงสิบ (Count from one to ten.)
   - CZ: Počítejte od jedné do deseti. | SK: Počítajte od jednej do desiatich. | EN: Count from one to ten.
5. `s_11_4_draft`: เบอร์โทรศัพท์หมายเลขศูนย์ (The phone number has digit zero.)
   - CZ: Telefonní číslo má číslici nula. | SK: Telefónne číslo má číslicu nula. | EN: The phone number has digit zero.

### Chapter 12 (Pronouns — Zájmena)
1. `s_12_0_draft`: ผมมาจากสโลวาเกียครับ (I come from Slovakia [male speaker].)
   - CZ: Pocházím ze Slovenska (muž). | SK: Pochádzam zo Slovenska (muž). | EN: I come from Slovakia.
2. `s_12_1_draft`: คุณชื่ออะไรครับ (What is your name?)
   - CZ: Jak se jmenujete? | SK: Ako sa voláte? | EN: What is your name?
3. `s_12_2_draft`: เขาเป็นเพื่อนของฉัน (He/she is my friend.)
   - CZ: On/ona je můj přítel. | SK: On/ona je môj priateľ. | EN: He/she is my friend.
4. `s_12_3_draft`: เราไปกินข้าวกัน (We go eat together.)
   - CZ: Pojďme se spolu najíst. | SK: Poďme sa spolu najesť. | EN: Let's go eat together.
5. `s_12_4_draft`: พวกเขาอยู่ที่ไหน (Where are they?)
   - CZ: Kde jsou oni? | SK: Kde sú oni? | EN: Where are they?

### Chapter 17 (Conjunctions & Prepositions — Spojky a předložky)
1. `s_17_0_draft`: ชาและกาแฟ (Tea and coffee.)
   - CZ: Čaj a káva. | SK: Čaj a káva. | EN: Tea and coffee.
2. `s_17_1_draft`: อยากไปแต่ไม่มีเวลา (I want to go but have no time.)
   - CZ: Chci jít, ale nemám čas. | SK: Chcem ísť, ale nemám čas. | EN: Want to go but have no time.
3. `s_17_2_draft`: กาแฟร้อนหรือเย็น (Hot or iced coffee?)
   - CZ: Horkou nebo ledovou kávu? | SK: Horúcu alebo ľadovú kávu? | EN: Hot or iced coffee?
4. `s_17_3_draft`: วางไว้บนโต๊ะ (Put it on the table.)
   - CZ: Položte to na stůl. | SK: Položte to na stôl. | EN: Put it on the table.
5. `s_17_4_draft`: อยู่ในห้อง (Inside the room.)
   - CZ: Je v pokoji. | SK: Je v izbe. | EN: Inside the room.

### Chapter 18 (Adverbs — Příslovce)
1. `s_18_0_draft`: รออยู่ข้างนอกครับ (Waiting outside.)
   - CZ: Čekám venku. | SK: Čakám vonku. | EN: Waiting outside.
2. `s_18_1_draft`: อยู่ข้างในบ้าน (Inside the house.)
   - CZ: Je uvnitř domu. | SK: Je vo vnútri domu. | EN: Inside the house.
3. `s_18_2_draft`: เดินตรงไปข้างหน้า (Walk straight ahead.)
   - CZ: Jděte přímo dopředu. | SK: Choďte priamo dopredu. | EN: Walk straight ahead.
4. `s_18_3_draft`: จอดรถไว้ข้างหลัง (Park the car behind.)
   - CZ: Zaparkujte auto vzadu. | SK: Zaparkujte auto vzadu. | EN: Park the car behind.
5. `s_18_4_draft`: รอตรงนี้สักครู่ (Wait right here a moment.)
   - CZ: Počkejte chvíli přímo tady. | SK: Počkajte chvíľu priamo tu. | EN: Wait right here a moment.

### Chapter 19 (Colours II — Barvy II)
1. `s_19_0_draft`: เสื้อตัวนี้สีส้ม (This shirt is orange.)
   - CZ: Toto tričko je oranžové. | SK: Toto tričko je oranžové. | EN: This shirt is orange.
2. `s_19_1_draft`: ท้องฟ้าสีครามสดใส (The sky is bright indigo blue.)
   - CZ: Nebe je jasně indigově modré. | SK: Nebo je jasne indigovo modré. | EN: The sky is bright indigo blue.
3. `s_19_2_draft`: รถคันนี้สีม่วง (This car is purple.)
   - CZ: Toto auto je fialové. | SK: Toto auto je fialové. | EN: This car is purple.
4. `s_19_3_draft`: ดอกไม้สีชมพูสวยมาก (The pink flower is very beautiful.)
   - CZ: Růžová květina je velmi krásná. | SK: Ružový kvet je veľmi pekný. | EN: The pink flower is very beautiful.
5. `s_19_4_draft`: ชอบสีทองหรือสีเงิน (Do you prefer gold or silver?)
   - CZ: Máte raději zlatou nebo stříbrnou? | SK: Máte radšej zlatú alebo striebornú? | EN: Do you prefer gold or silver?

### Chapter 20 (Time II — Čas II)
1. `s_20_0_draft`: ตอนนี้เวลาเก้าโมงเช้า (It is now 9:00 AM.)
   - CZ: Teď je devět hodin ráno. | SK: Teraz je deväť hodín ráno. | EN: It is now nine o'clock in the morning.
2. `s_20_1_draft`: เจอกันตอนเที่ยง (See you at noon.)
   - CZ: Uvidíme se v poledne. | SK: Uvidíme sa na obed. | EN: See you at noon.
3. `s_20_2_draft`: เครื่องบินออกกี่โมง (What time does the plane depart?)
   - CZ: V kolik hodin odlétá letadlo? | SK: O koľkej hodine odlieta lietadlo? | EN: What time does the plane depart?
4. `s_20_3_draft`: อีกสิบห้านาทีจะถึง (Arriving in another fifteen minutes.)
   - CZ: Dorazí za patnáct minut. | SK: Dorazí o pätnásť minút. | EN: Arriving in fifteen minutes.
5. `s_20_4_draft`: ร้านเปิดตอนสองทุ่ม (The shop opens at 8:00 PM.)
   - CZ: Obchod otevírá ve 20:00. | SK: Obchod otvára o 20:00. | EN: The shop opens at 8:00 PM.

### Chapter 21 (Words with ใ / Mai Muan — Slova s aj)
1. `s_21_0_draft`: บ้านหลังนี้ใหม่อยู่ใกล้แม่น้ำ (This new house is near the river.)
   - CZ: Tento nový dům je blízko řeky. | SK: Tento nový dom je blízko rieky. | EN: This new house is near the river.
2. `s_21_1_draft`: คนไทยมีน้ำใจมาก (Thai people are very generous/kind-hearted.)
   - CZ: Thajci jsou velmi laskaví a pohostinní. | SK: Thajci sú veľmi láskaví a pohostinní. | EN: Thai people are very generous.
3. `s_21_2_draft`: วางไว้ในกล่องใหญ่ (Put it inside the big box.)
   - CZ: Položte to do velké krabice. | SK: Položte to do veľkej škatule. | EN: Put it inside the big box.
4. `s_21_3_draft`: ใครอยากไปบ้าง (Who wants to go?)
   - CZ: Kdo chce jít? | SK: Kto chce ísť? | EN: Who wants to go?
5. `s_21_4_draft`: ใส่เสื้อสีขาว (Wear a white shirt.)
   - CZ: Oblečte si bílé tričko. | SK: Oblečte si biele tričko. | EN: Wear a white shirt.

---

## 3. Editorial Review Sign-Off Status
- [ ] Native Thai language review of tone marks and naturalness
- [ ] Czech phonetic (`czph`) and Slovak phonetic (`skph`) accuracy check
- [ ] Word-boundary segmentation verified against standard Thai dictionary
- [ ] Status: **PROPOSAL ONLY - DO NOT SHIP TO PRODUCTION UNTIL APPROVED**
