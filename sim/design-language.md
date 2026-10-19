# Design 01: Language (growing, splitting, drifting): DRAFT, not locked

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
- How fast real vocabularies change per generation (core vocabulary replacement rates) and the known caveats of dating splits from word lists. PARTLY ANSWERED in research pass 2 (see "Numbers" below); the caveats are still not read first-hand.
- Size of a hunter-gatherer working vocabulary; typical band language group sizes (people per language) in forager societies.
- Sound inventory ranges across living languages (so the starting set is not invented).
- Real contact-to-mutual-intelligibility cases (dialect chains, trade pidgins).
- How children acquire words (timing, who they copy).

## Honest limits
- We cannot reconstruct real 12,000-year-old languages. The sim models the process, not the actual words.
- Early-language capacity is an ASSUMPTION (modern humans: full language), stated openly.
- Cost: word-forms per person grows with population; keep per-band shared dictionaries with small per-person differences, so it stays cheap (about a few hundred concepts per band, not per person). Preparing now vs later: cheap now (a field and a copy step), a rebuild later if names are bolted on afterwards.

## Numbers (research pass 2)
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Time for one core word to be replaced | about 750 years (rarely used meanings) to about 10,000 years (most used) | SOURCED, VERIFY (second-hand: read through a news article plus the abstract, not the paper) | Pagel, Atkinson and Meade 2007, Nature 449:717 ([abstract](https://doi.org/10.1038/nature06176); [Scientific American report](https://www.scientificamerican.com/article/use-it-or-lose-it-why-lan)); 200 meanings, 87 Indo-European languages |
| Share of rate differences explained by how often a word is used | about 50% | SOURCED (abstract) | same |
| Different word roots per meaning across the 87 languages | 1 ("two") to 46 ("bird") | SOURCED, VERIFY (news report) | same |
| Chance per year that a whole community replaces a core word | about 0.13% (fast words) to 0.01% (slow words) | ESTIMATE, VERIFY | 1 / 750 = 0.13%; 1 / 10,000 = 0.01% (R8 section 3) |
| Expected replacements over a 1,000-year run | fast words about once; slow words almost never | ESTIMATE | 1,000 / 750 = 1.3; 1,000 / 10,000 = 0.1 |
| Rarely used irregular verbs regularise faster | a verb used 100 times less often regularises about 10 times faster; 98 of 177 Old English irregular verbs still irregular | SOURCED, VERIFY (news report of Lieberman et al. 2007, Nature) | same Scientific American report |
| Copy error per sound, per learner | not set | ASSUMPTION | no source; the rates above are for whole languages over millennia, not for one person copying |
| Classic Swadesh retention (about 80 to 86% per 1,000 years) | not used | not used | known only from general reading, not read in pass 2 (R8 gap 11) |

**How these numbers are used.** The rates above describe whole languages over thousands of years. In this design, drift comes from per-person copy errors, so the Pagel rates are a yardstick: after a run, measure how often each band's word for a core meaning changed, and compare with 750 to 10,000 years, with frequently used words changing slowest. R8 also suggests using the rates directly as a per-meaning replacement chance in each band's shared dictionary. That would make drift an input, not an outcome. See "Changed in research pass 2" for the open choice.

## Test
Two bands split with same dictionary, zero contact: overlap falls over generations along a curve we then compare to the published rates (core words replaced every 750 to 10,000 years, frequent words slowest; Pagel et al. 2007, VERIFY). With contact: overlap stays high. Repeat-run with same seed gives identical results.

## Changed in research pass 2
- Core word replacement time added: about 750 to 10,000 years per word, set by how often the word is used (Pagel, Atkinson and Meade 2007). Marked VERIFY: read second-hand through a news article and the abstract.
- Per-year community replacement chance 0.13% to 0.01% (ESTIMATE, VERIFY).
- Swadesh retention figure deliberately NOT used (not read in this pass).
- **Open choice for Tyler (conflict between R8 and this design):** R8 suggests putting the 750 to 10,000 year rates in as a per-meaning replacement chance. This design makes drift emerge from per-person copy errors, with the rates kept as a yardstick. The design keeps the yardstick use for now (no dial). Using them as input would be simpler and cheaper but would make drift speed a set value, not a result.
- Still NEEDS RESEARCH: per-sound copy error; working vocabulary size; people per language in forager groups; sound inventory ranges; Gray and Atkinson 2003 and Chang et al. 2015 caveats on dating splits.
