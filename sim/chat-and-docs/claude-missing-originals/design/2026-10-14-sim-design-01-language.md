# Design 01: Language (growing, splitting, drifting) — DRAFT, not locked

Date 2026-10-14. First item from plan section 8 ("not yet thought through"). Layer: L5 Minds + memory-and-culture strand. Numbers marked NEEDS RESEARCH are not set; nothing here is a dial.

## What it is, in plain English
Each person carries a small private vocabulary: a word (a sound pattern) tied to a thing, action or person they have a use for. Words are learned from people they spend time with, passed on to children, and sometimes invented. Because copying is imperfect, words slowly change. When two groups stop meeting, their words drift apart until they cannot understand each other. Nobody decides this; it falls out of who talks to whom.

## Why it matters to the sim (not decoration)
- Knowledge strand: teaching a skill needs words. A shared language makes teaching faster; a gap between bands slows trade, barter and merging.
- Society: bands that cannot talk treat each other as strangers (fear, fights); bands that can, barter and intermarry.
- Naming: places, people and discoveries get names from the people who made them. This also fixes the "unique names" item on the sim list.

## Mechanism (small, all emergent)
1. **Vocabulary per person:** a set of concepts they know, each with a word-form. A concept enters a person's set only if they have met the thing (no words for things never seen).
2. **Word-form:** a short string built from a fixed set of sounds (the sound inventory is shared at the start, as humans have the same mouths).
3. **Learning:** a child copies words from the people they hear most, weighted by time together (mother and band first). Copy has a small error chance per sound. Errors are the only source of drift.
4. **Coining:** when a person needs a concept with no word (new tool, new place) they coin a form; if others adopt it by use, it spreads. Whether it spreads depends on that person's standing (leaders and skilled people get copied more) and contact.
5. **Contact decides everything:** words move only along real contact (same band, visits, barter, marriage). No contact for generations means independent errors pile up.
6. **Mutual understanding:** the overlap between two people's word-forms for shared concepts. High overlap: easy trade and teaching. Low: they gesture, trade is slower and trust lower. Overlap is measured, never set.
7. **Loss:** a word dies when the last person who uses it dies, same as knowledge.

## What it plugs into (fixed hand-offs)
- Reads from L5: who a person spends time with; from L7: contact events (visits, barter, marriage, splits, merges).
- Writes to L5/L6: teaching speed multiplier comes from measured overlap, not a typed number; names for catalog entries and places.
- Viewer: a language-tree view (which bands share roots), and names shown in the chronicle.

## What to research before numbers are set (NEEDS RESEARCH, ask Tyler before any web pull)
- How fast real vocabularies change per generation (core vocabulary replacement rates) and the known caveats of dating splits from word lists.
- Size of a hunter-gatherer working vocabulary; typical band language group sizes (people per language) in forager societies.
- Sound inventory ranges across living languages (so the starting set is not invented).
- Real contact-to-mutual-intelligibility cases (dialect chains, trade pidgins).
- How children acquire words (timing, who they copy).

## Honest limits
- We cannot reconstruct real 12,000-year-old languages. The sim models the process, not the actual words.
- Early-language capacity is an ASSUMPTION (modern humans: full language), stated openly.
- Cost: word-forms per person grows with population; keep per-band shared dictionaries with small per-person differences, so it stays cheap (about a few hundred concepts per band, not per person). Preparing now vs later: cheap now (a field and a copy step), a rebuild later if names are bolted on afterwards.

## Test
Two bands split with same dictionary, zero contact: overlap falls over generations along a curve we then compare to the published rates. With contact: overlap stays high. Repeat-run with same seed gives identical results.
