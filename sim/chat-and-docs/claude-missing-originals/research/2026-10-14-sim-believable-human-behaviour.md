# Believable Human Behaviour for Thousands of NPCs: Cheap, Codeable Rules

Research brief for a living-world simulation: ten bands of 30 to 50 characters, one seeded drive (survive and carry the line on), everything else emergent. Gather-only. Nothing here has been built or tested. This extends the earlier report on civilisation tech and NPC identity (it already covers skill-tree identity, the 160-byte identity record, DF/RimWorld/CK3 basics and the 30 to 50 / 100 to 150 split sizes), so those points are only referenced, not repeated.

**How to read this.** Plain paragraphs are facts from the cited sources. Paragraphs marked **Pattern** are suggestions for the sim, numbered P1 to P35. Every cost figure (bytes, operations per tick) is my own estimate, not a measurement, and is labelled as such. A "tick" here means one decision step for one character; the existing sim uses 1 tick = 1 day.

---

## 0. The short version

1. The games that feel human do not simulate minds. They keep **a few visible numbers per person, a stack of small labelled reasons, and a memory of big events**, then make behaviour visibly obey them. Tarn Adams (Dwarf Fortress) says descriptions only land when a mechanic reflects them; a "nervous foot-tapping" detail with no system behind it did not produce stories ([Adams, Characterization and Emergent Narrative in Dwarf Fortress](https://wileywiggins.com//documents/dorf/Adams%20-%20Characterization%20and%20Emergent%20Narrative%20in%20Dwarf%20F.pdf)).
2. Real people under survival pressure do not optimise. They take the first workable option (satisficing), copy what worked before, lean on habit and emotion, and become risk-seeking when the situation is already bad. These are all cheaper to code than optimising.
3. Most of what looks like "personality" in a small band is **relationships**: who you owe, who wronged you, who you trust, what people say about you. Reputation plus gossip is the cheapest known way to turn individual choices into group norms.
4. Leadership, rules and culture do not need their own systems. Forager bands level out would-be bosses through gossip, mockery and exile; hierarchy grows only when something can be stored, owned and withheld. A norm is a shared opinion that people are willing to pay a small price to enforce.
5. The things that **break the illusion** are consistent across games: behaviour that ignores a visible trait, hidden mechanics that read as random, whole groups played as one stereotype, and trivial events that cause huge swings.

---

## 1. What the sim games actually do (and what breaks)

| Game | What makes a character feel like an individual | What breaks it | Source |
|---|---|---|---|
| **Dwarf Fortress** | About 50 hidden personality facets scored 0 to 100, about 78% of creatures land in the 40 to 60 band and show nothing, so only a few outliers get described. Needs derived from personality. Stress built from many small emotions. Short-term memory that gets overwritten plus a permanent deeper layer that can shift personality. | The first happiness model caused "tantrum spirals" that collapsed fortresses. Arcs can hinge on trivial events (Adams cites being caught in the rain). The wiki lists many facet effects as unknown, which reads as noise. Society (rumours, grudges, religion) got less development than inner life. | [DF Wiki: Personality](https://dwarffortresswiki.org/index.php/Personality); [DF Wiki: Stress](https://dwarffortresswiki.org/index.php/Stress); [Adams](https://wileywiggins.com//documents/dorf/Adams%20-%20Characterization%20and%20Emergent%20Narrative%20in%20Dwarf%20F.pdf) |
| **RimWorld** | Every pawn holds an opinion of every other pawn, built from beauty, traits, random chats and events. Mood is a sum of labelled thoughts. Mental breaks start at set mood thresholds, and traits move the thresholds. | The wiki flags that thought durations are poorly documented, i.e. the player cannot always see why. Insults trigger fights at a small fixed chance, which can feel arbitrary. | [RimWorld Wiki: Social](https://rimworldwiki.com/wiki/Social); [RimWorld Wiki: Mood](https://rimworldwiki.com/wiki/Mood) |
| **The Sims** | Eight need meters plus five personality traits; objects "advertise" what they satisfy, so intelligence sits in the world, not the character. | Characters are visibly simple and the game does not hide it; the essay argues players need a clear mental model before they project depth. | [Grand Text Auto: The Sims](https://grandtextauto.soe.ucsc.edu/2008/03/13/ep-83-the-sims/) |
| **Crusader Kings 3** | Up to 3 personality traits per character, each with opposites. Shared traits add 10 opinion, opposed traits subtract 10. Acting against your traits adds stress. Children take on a trait from their guardian at ages 9, 11 and 13. | Traits are hard to change (usually only through a mental break), so characters can feel static. | [CK3 Wiki: Traits](https://ck3.paradoxwikis.com/Traits) |
| **Mount & Blade (Bannerlord)** | Named traits such as Honor, Mercy and Generosity change what a lord will do. Honorable lords keep promises and stay loyal even to bad masters; Generosity is loyalty to kin, comrades and those who did them favours, not general kindness. | The source covers only some traits and gives no numbers. | [Honor and Generosity (fan guide)](https://www.magicgameworld.com/honor-generosity-mount-blade-ii-bannerlord/) |
| **Kenshi** | Recruits join for personal reasons (debts, protection, wanderlust). Injured or grieving characters remember the player and may take revenge. | One paper argues individuals have little influence (change comes through factions) and that some factions are stereotyped ("Planet of Hats"). | [Knezek, GDC 2022 poster paper](https://media.gdcvault.com/GDC+2022/Game+Narrative+Poster+Review/Knezek+Paper.pdf) |
| **Shadow of Mordor (Nemesis)** | Each captain is generated with a role, clan, a set of strengths, weaknesses and angers, a name, a personality and visible wounds. Orcs that kill the player are promoted. Captains remember the player and return for revenge. | Not covered in the sources read. | [Game Developer analysis](https://www.gamedeveloper.com/design/core-system-analysis-of-middle-earth-shadow-of-war); [Wikipedia](https://en.wikipedia.org/wiki/Middle-earth:_Shadow_of_Mordor) |

Three lessons cut across all of these.

- **Show only the extremes and make them bite.** DF shows a handful of outlier facets per creature. Adams reports that likes and dislikes were the most effective early system because description, mechanics and player agency all connected ([Adams](https://wileywiggins.com//documents/dorf/Adams%20-%20Characterization%20and%20Emergent%20Narrative%20in%20Dwarf%20F.pdf)).
- **Memory of specific events with a named cause is what players retell.** Nemesis orcs, Kenshi grudges and DF core memories all work this way (sources above).
- **Players project.** RimWorld's designer argues minds see stories given slight suggestion (quoted in the earlier report). This means believability costs less than it seems, as long as the system does not contradict itself.

**Pattern P1: Make every visible label a causal rule.** If a character is called "stingy", it must share less, and the log should say why. Cost: none beyond the rule itself.

**Pattern P2: Guard against runaway moods.** DF's original model produced tantrum spirals. Its replacement splits stress into a fast short-term number (range -100,000 to +100,000) and a slow long-term number that rises by at most about 20,160 per year and falls by at most about 43,564 per year, with breakdowns needing both high ([DF Wiki: Stress](https://dwarffortresswiki.org/index.php/Stress)). Copy the shape: one fast mood, one slow strain, and a break only when both are high. Cost: 2 numbers per character (about 4 bytes), roughly 6 arithmetic operations per tick (estimate).

---

## 2. Decisions under survival pressure

### 2.1 Satisficing instead of optimising

Herbert Simon's idea: set an aspiration level, take the first option that meets it, and lower the bar if nothing qualifies after a while ([Wikipedia: Satisficing](https://en.wikipedia.org/wiki/Satisficing)). In one study of 628 used-car dealers, 97% priced this way, cutting the price about 3% after 24 days without a sale (same source).

**Pattern P3: Aspiration levels instead of "pick the best".** Each character holds a per-need aspiration (for example, "enough food for 5 days"). Candidate tasks are checked in a personal order; the first that meets the aspiration wins. If a full day passes with no match, the aspiration drops a notch; if a good streak continues, it creeps up. Hunger, cold and past starvation lower it, which produces "taking any food at all" desperation without a special case. Cost: 1 number per need (about 3 bytes), and the loop usually exits after 2 to 3 options, cheaper than scoring all (estimate).

### 2.2 Recognition and simple trees

Gary Klein's recognition-primed model says experts usually consider one plausible option, mentally check it, and go if it holds. Novices cycle through more options ([Wikipedia: Recognition-primed decision](https://en.wikipedia.org/wiki/Recognition_primed_decision)). Fast-and-frugal trees ask one ranked question at a time with an exit at every level, and the cited studies report them as accurate as heavier models, and best when training data is small, under about 80 trials ([Wikipedia: Fast-and-frugal trees](https://en.wikipedia.org/wiki/Fast-and-frugal_trees)).

**Pattern P4: Experience decides how many options you look at.** A character with high skill in an area checks one remembered option, then goes. A novice scores 3 to 4 and sometimes picks badly. This makes veterans look decisive and beginners look hesitant at no extra cost; it is actually cheaper for the expert. Cost: 0 extra memory (skill already exists).

**Pattern P5: Crisis rules as short ordered questions.** For events like fire, raid, flood or sudden illness, use a 3 to 5 question tree per temperament band (for example: "is my child near? then go to child; else is the exit within 10 steps? then flee; else help whoever is closest"). Cost: about 5 comparisons per decision (estimate).

### 2.3 Utility scoring and habits

The Sims' approach (score every available action against needs, with personality shaping the preferences) is called a utility system. Behaviour trees need designers to fix priority order; utility systems let behaviours rank themselves by score ([Wikipedia: Utility system](https://en.wikipedia.org/wiki/Utility_system)). The existing sim already scores tasks; the research suggests adding **response curves** (a small curve mapping a need level to a score) so urgency rises smoothly instead of in steps, which is what Dave Mark's approach describes (same source; also [GDC 2013 session listing](https://www.gdcvault.com/play/1018040/Architecture-Tricks-Managing-Behaviors)).

**Pattern P6: Habit weight on tasks.** Add a small bonus (for example +10 to +30% of the score) for "what I did yesterday" and "what I did in this season last year". Characters then keep routines until something changes, which reads as personality, and it lets the sim use the existing "couch mode" re-think rule safely. The bonus is higher for conscientious and patient characters and lower for curious ones. Cost: 1 byte of last-task per character; negligible (estimate).

**Pattern P7: Update scheduling.** The GDC session on managing behaviours under tight budgets lists spreading AI work across time as a core technique ([GDC 2013](https://www.gdcvault.com/play/1018040/Architecture-Tricks-Managing-Behaviors)). The existing "re-think every 7 days or on change" rule is exactly this. Extend it with **staggered phases** so characters re-think on different days (id modulo 7), which spreads CPU load evenly and avoids synchronised behaviour. No source gives cost numbers; this is standard practice and the saving is an estimate (up to about 7 times fewer full evaluations).

### 2.4 Risk depends on your situation, not just your character

Foraging theory's energy budget rule: when the expected food budget is above the survival threshold, be risk-averse and prefer the steady option; when it is below, be risk-prone and prefer the gamble. Early experiments supported it, later reviews found weaker support in larger species, and one 2015 paper argues the effect is strong only near the threshold ([arXiv 1504.04986](https://arxiv.org/pdf/1504.04986)). Prospect theory adds that people judge outcomes against a reference point, losses weigh roughly twice as much as equal gains for some people, and people are risk-seeking when facing likely losses ([Wikipedia: Prospect theory](https://en.wikipedia.org/wiki/Prospect_theory)).

**Pattern P8: Risk follows the larder, scaled by temperament.** Each task has a "steady" or "gamble" tag (gathering roots vs hunting a big animal; staying vs crossing hostile land; helping the sick vs avoiding them). Risk appetite = boldness plus a hunger/desperation term that grows as stores fall below a threshold. Well-fed characters choose steady options; starving ones gamble. Boldness shifts the threshold, not the rule, so a bold person gambles earlier. Cost: 1 comparison per candidate (estimate); no new storage if boldness exists.

**Pattern P9: Loss aversion in sharing and moving.** Weigh "giving up what I already hold" about 1.5 to 2 times heavier than "gaining the same amount". This makes people cling to camps, huts and stored food, and makes the band slow to move, which matches the earlier report's finding that bands with huts, fields and wells should be stricter about moving. The 2x figure is from prospect theory ([source](https://en.wikipedia.org/wiki/Prospect_theory)); the specific game weights are estimates.

### 2.5 Panic is rarer than games assume

The popular picture is that crowds panic and trample each other. The sources say otherwise: experts argue true panic is fairly rare, and the dangerous factors are crowd density and breakdowns in communication ([Wikipedia: Crowd psychology](https://en.wikipedia.org/wiki/Crowd_psychology)). In a study of 21 survivors of 11 mass emergencies (including Hillsborough), 12 described a sense of unity and reported more helping, including strangers, and more orderly behaviour; 9 said everyone looked out for themselves ([British Psychological Society digest of Drury et al.](https://digest.bps.org.uk/2009/08/26/emergencies-inspire-crowd-cooperation-not-panic/)). The "tend-and-befriend" model proposes that under threat people also seek out and protect their group, though the source calls it speculative and notes mixed cross-cultural evidence ([Wikipedia: Tend-and-befriend](https://en.wikipedia.org/wiki/Tend-and-befriend)).

**Pattern P10: Emergencies pull people toward their group, with a minority who flee.** On a shock (raid, outbreak, fire), most characters move toward kin and close friends first; a minority with high anxiety and low bond count flee alone. Visible panic (freezing, running the wrong way) is reserved for a small tail, so when it happens it is memorable. Cost: one check per affected character at the moment of the shock, not per tick (estimate).

**Pattern P11: Sacrifice as a trade-off, not a special case.** Compare "my survival chance lost" against "relatedness times the benefit to the other" (Hamilton's rule, rB > C, in [Wikipedia: Kin selection](https://en.wikipedia.org/wiki/Kin_selection)). A parent weighs their child's survival at about 0.5 times, a sibling about 0.5, a cousin about 0.125 (standard relatedness values; the page explains the coefficient but I am quoting the usual textbook values from memory, so treat them as unverified here). Add a bond term for close friends so a best friend can outrank a distant cousin. Cost: a handful of multiplications per rescue decision (estimate).

### 2.6 Changing your mind

Satisficing already allows it (the aspiration drops). Add two more cheap triggers.

**Pattern P12: Re-think triggers.** Interrupt the "couch mode" delay when: a need crosses an aspiration line, a bond is hurt or gained, a big event is witnessed, or the leader gives an order. Otherwise stay committed (see sunk cost in section 5). Cost: event checks only; no per-tick cost beyond what exists.

---

## 3. Relationships

### 3.1 Opinion as a stacked sum of reasons (RimWorld model)

RimWorld holds an opinion between every pair of pawns, made from a base, traits, events with set size and duration, and random chats. Roughly: opinion above 20 means friend, below -20 means rival, between is acquaintance; a deep talk gives a large boost lasting about 20 days; insults carry about a 4% chance of a fight; pawns aged 16+ can attempt romance about every 12 days, rejection costs opinion on both sides; an affair costs the betrayed partner about 70 points ([RimWorld Wiki: Social](https://rimworldwiki.com/wiki/Social)). A hidden compatibility value mixes a random draw (average about 0.3) with an age-gap score (same source). CK3 does the same with a simpler rule: shared trait +10, opposed trait -10 ([CK3 Wiki: Traits](https://ck3.paradoxwikis.com/Traits)).

**Pattern P13: Opinion = base + sum of timed reasons.** Store, per bond, one "base" number that moves slowly with shared time, plus up to 3 to 4 "recent reasons" each with a size and an expiry day. Opinion is derived when needed. This gives the player and the log a reason ("insulted at harvest, 12 days left") for free. Cost: about 8 to 12 bytes per bond; the existing 8 to 16 bonds per character would be about 100 to 200 bytes (estimate, extends the earlier report's 70-byte bond estimate). Compute cost: only on interaction, not per tick.

### 3.2 Bonds are capped, so most people are strangers

Dunbar's layers: about 5 closest, about 15, about 50 and about 150, with about 40% of social time going to the inner 5 and about two-thirds to the inner 15; his group size estimate has a wide error range (100 to 230) and has been criticised, including a reanalysis that produced much lower numbers ([Wikipedia: Dunbar's number](https://en.wikipedia.org/wiki/Dunbar%27s_number)). The page gives 30 to 50 as typical hunter-gatherer band size.

**Pattern P14: Tiered bond slots.** Each character keeps a tiny inner ring (up to 5: partner, closest kin and friends), a middle ring (up to about 15) and a "known" list for the rest of the band (a band of 30 to 50 means everyone can be known, so no cap needed inside the band). Interaction frequency is weighted by ring (the 40/20/rest shape above). New bonds replace the weakest in a ring when full. This also yields jealousy and loss: a ring spot is valuable. Cost: 15 to 20 ids plus values per character, about 100 to 150 bytes (estimate). Per-tick cost is near zero if interactions are sampled (see P15).

**Pattern P15: Sample interactions, do not simulate every pair.** Per character per day, draw 1 to 3 interactions from the rings with ring-weighted odds (about 40% inner ring). 40 people times 2 draws is 80 interactions per band per day (estimate). RimWorld uses random chats weighted by compatibility the same way ([RimWorld Wiki: Social](https://rimworldwiki.com/wiki/Social)).

### 3.3 Trust, reciprocity and grudges

Axelrod's computer tournaments were won by tit-for-tat: be nice first, retaliate when wronged, forgive when the other cooperates, and be easy to read. In noisy settings two tit-for-tat players can lock into endless revenge after one error, and "generous" tit-for-tat, which sometimes forgives, breaks the cycle ([Wikipedia: Tit for tat](https://en.wikipedia.org/wiki/Tit_for_tat)).

**Pattern P16: Generous tit-for-tat for favours and sharing.** Each bond keeps a signed ledger (favours given minus received, capped). Help if the ledger is not too negative or the person is kin or in the inner ring. After being wronged, retaliate, but forgive with a probability set by agreeableness (for example 10 to 30%). Without forgiveness, small errors (misread hunger, a missed hand-off) escalate into feuds that are not believable. Cost: 1 signed byte per bond (estimate).

**Pattern P17: Grudges as slow-decaying, event-tied entries.** The Nemesis system and Kenshi both rely on a named, remembered wrong ([Game Developer](https://www.gamedeveloper.com/design/core-system-analysis-of-middle-earth-shadow-of-war); [Knezek](https://media.gdcvault.com/GDC+2022/Game+Narrative+Poster+Review/Knezek+Paper.pdf)). Store the cause (event type, who, when) with the bond so the character can say it back. Decay is slow for grudges involving kin and fast for small insults. Cost: part of the bond record; the 400-event private memory already in the sim can hold the story.

### 3.4 Reputation and gossip

Indirect reciprocity: you help people with good reputations; cooperation can survive when the chance of knowing someone's reputation (q) exceeds the cost-to-benefit ratio of helping (c/b) ([Wikipedia: Indirect reciprocity](https://en.wikipedia.org/wiki/Indirect_reciprocity)). Gossip is how reputations travel. Dunbar proposes gossip replaced grooming as groups grew, and about 65% of conversation concerns social topics ([Wikipedia: Gossip](https://en.wikipedia.org/wiki/Gossip)). Among the Ju/'hoansi, Wiessner recorded 308 conversations: 63% included praise or criticism, and criticism was by far the more common (56% vs 7% for praise) ([Wiessner 2005](https://www.the-brights.net/morality/statement_3_studies/DOI/10.1007_s12110-005-1000-9.pdf)).

**Pattern P18: Reputation is what others believe, spread by gossip.** Keep a small per-observer opinion of others' general character (a "good / stingy / hot-tempered" score), updated two ways: (a) by witnessing (high weight), and (b) by hearing from a friend (lower weight, scaled by trust in the teller). Each day, a character picks one conversation partner and passes on one item (their most emotionally charged recent memory about a third person). This gives you consistent "everyone knows" effects without a global reputation number. The existing sim already has reputation; the change is to make it **per-observer and moved by gossip**, which also lets two bands hold different views of the same person. Cost: one reputation byte per known person (30 to 50 bytes per character) and about 1 gossip exchange per character per day (estimate). q in the indirect reciprocity rule (above) is then the share of the band that has heard.

**Pattern P19: Gossip skews negative and has a source.** Bad news is shared more than good (Ju/'hoansi data above), and the gossiper loses a little standing when caught spreading false claims (the Gossip page notes frequent gossipers are seen as less liked). Keeping a "who told me" id lets the sim trace rumours and lets lies backfire. Cost: 1 id per remembered rumour.

### 3.5 Kin loyalty

Hamilton's rule says helping kin pays when relatedness times benefit exceeds the cost; the page stresses that context cues (shared upbringing, familiarity, proximity) are likelier recognition routes than direct gene detection, and lists food sharing, inheritance and endurance experiments that scale with closeness ([Wikipedia: Kin selection](https://en.wikipedia.org/wiki/Kin_selection)). Bannerlord's Generosity trait models loyalty to kin and comrades who did favours, even to the point of overlooking their wrongs against others ([fan guide](https://www.magicgameworld.com/honor-generosity-mount-blade-ii-bannerlord/)).

**Pattern P20: Kin bias as a multiplier, derived from upbringing.** Treat "kin" as people raised together plus known blood relatives. Add a multiplier to help, forgiveness and the weight of testimony, scaled by relatedness and by a "loyalty vs fairness" trait. Loyal characters overlook kin's wrongs; fair characters do not. This produces nepotism, family feuds and tragic choices from one multiplier. Cost: 1 byte for the trait; relatedness can be looked up from the family links.

### 3.6 Romance, jealousy, betrayal

The Westermarck effect: people raised together in early childhood (the page says before about age six) tend not to be sexually attracted to each other; in Israeli kibbutzim, of nearly 3,000 marriages only 14 were between peers from the same group, though later researchers found attraction that was never acted on, so norms also play a part ([Wikipedia: Westermarck effect](https://en.wikipedia.org/wiki/Westermarck_effect)). Jealousy is described as a response to a perceived threat to the relationship, higher when a person has invested more or expects exclusivity; common responses are mate-retention tactics, monitoring a rival, and withdrawal; the page warns the sex-difference evidence is contested and often from student samples ([Wikipedia: Jealousy](https://en.wikipedia.org/wiki/Jealousy)). RimWorld penalises affairs heavily and lowers opinion of ex-partners ([RimWorld Wiki: Social](https://rimworldwiki.com/wiki/Social)).

**Pattern P21: Romance as a bond type with a few simple gates.** Eligible if: not raised together, similar values, opinion above a threshold, both free (or a norm allows otherwise). Attempts are rare and rate-limited (RimWorld uses about every 12 days). Rejection costs a little opinion and is remembered. The sim already pairs by closeness, similar values and not close kin; the addition is attempt-and-rejection as events that can be gossiped about.

**Pattern P22: Jealousy as a rival-detection trigger, not a mood.** When a partner's time or favours with a third person rises (a ledger trend, not a flag), a jealous-prone character raises a "rival" tag and chooses from a short menu: confront, withdraw, guard, gossip. Betrayal (a confirmed breach) creates a long-lived grudge on both the partner and the rival and a reputation hit with the observer's friends. Cost: one comparison per partner per day (estimate), with the outcome logged as a memory.

---

## 4. Personality: a distinct individual from a few traits

**What the science says.**
- The Big Five (openness, conscientiousness, extraversion, agreeableness, neuroticism) are continuous scales. Twin-study heritability averages reported on the Wikipedia page: openness about 57%, extraversion about 54%, conscientiousness about 49%, neuroticism about 48%, agreeableness about 42% ([Wikipedia: Big Five](https://en.wikipedia.org/wiki/Big_Five_personality_traits)). So roughly half comes from inheritance and half from environment, which matches the sim's "blend both parents plus drift, then drift toward how parents act".
- Personality is fairly stable in adulthood. It develops most in childhood and adolescence, then agreeableness and conscientiousness tend to rise and neuroticism and openness to fall with age. Big life events, especially adversity, can cause small but lasting shifts (higher neuroticism after long hardship) ([Wikipedia: Personality changes](https://en.wikipedia.org/wiki/Personality_changes)).
- The Big Five is not universal. Among 632 Tsimane adults (forager-farmers in Bolivia) the five-factor structure did not fit; two dimensions, prosociality and industriousness, did ([Newswise summary](https://www.newswise.com/articles/universal-personality-traits-don-t-necessarily-apply-to-isolated-indigenous-people)). For a small-band game that is a useful hint: a very small number of traits is defensible. The existing five (bold, kind, greedy, curious, patient) are close to this and do not need replacing.
- Games use 3 (CK3), 5 (The Sims) or about 50 hidden facets with only outliers shown (DF) (sources in section 1). The DF point matters most: about 78% of creatures are in the neutral middle of each facet ([DF Wiki: Personality](https://dwarffortresswiki.org/index.php/Personality)), so any one character shows only a few strong traits.

**Pattern P23: Few traits, drawn bell-shaped, with a "stand-out" label.** Keep the 5 trait scores as 0 to 255 numbers drawn from a bell curve (sum of 3 dice) so most people are middling. Mark a trait as "defining" only when it is in the outer band (for example beyond the top or bottom 10%); show only those. A band of 40 then has about 4 people with a given extreme trait, enough that they are "the bold one" and "the stingy one" of the camp. Cost: 5 bytes per character (already in the sim), plus a label recomputed only when a trait moves across a line (estimate).

**Pattern P24: Trait pairs make people rare and recognisable.** Individual traits repeat across a band, but combinations do not (bold and greedy, kind and patient). Naming only the top two defining traits (bold-greedy "the chancer") gives about 10 to 20 recognisable types from 5 scales at negligible cost. This is an estimate based on CK3's 3-trait cap ([CK3 Wiki](https://ck3.paradoxwikis.com/Traits)).

**Pattern P25: Slow drift from lived events.** Move traits by small steps (for example 1 to 3 points) on core events only (a death in the family, a betrayal, a famine survived), and let age push agreeableness and conscientiousness up and neuroticism down slowly. DF's two-layer memory (a seasonal layer that can be overwritten, plus a permanent layer that shifts personality) is the template ([Adams](https://wileywiggins.com//documents/dorf/Adams%20-%20Characterization%20and%20Emergent%20Narrative%20in%20Dwarf%20F.pdf)); the earlier report cites a 1 in 3 chance of promotion to core memory on recall. Cost: only on events.

**Pattern P26: Stress when acting against character (CK3).** Acting against a defining trait adds stress; amount scales with how strong the trait is ([CK3 Wiki: Traits](https://ck3.paradoxwikis.com/Traits)). A greedy character who is made to share carries a little strain. This both keeps behaviour consistent and creates plausible "snaps" later. Cost: 1 number (the strain) already described in P2.

**Pattern P27: Mood as stacked reasons that decay.** RimWorld sums labelled thoughts into a target mood; the bar moves toward the target at a limited speed (+12 per hour rising, -8 falling), mental breaks sit at about 35%, 20% and 5%, and traits shift those thresholds ([RimWorld Wiki: Mood](https://rimworldwiki.com/wiki/Mood)). Use the same shape: 4 to 6 recent "thoughts" with a size and expiry, one mood number that eases toward their sum, and break thresholds shifted by neuroticism and a toughness trait. Break types come from temperament: bold goes to a fight, kind to withdrawal, greedy to hoarding or theft, curious to wandering off. DF tags bravery as slowing stress build and anxiety as speeding its fade ([DF Wiki: Stress](https://dwarffortresswiki.org/index.php/Stress)). Cost: about 6 to 8 bytes for the reasons, 2 for the mood, and a handful of operations per tick (estimate).

**Pattern P28: Mood spreads through the band.** Emotions pass between people: mimicry feeds the feeling, and moods spread through close social networks. Authors also note susceptibility differs, that very stressed people catch it more, and that strong ties to affected people raise the risk ([Hatfield, Forbes and Rapson 2013](https://elainehatfield.com/uploads/3/2/2/5/3225640/125._hatfield_forbes__rapson_2013.pdf)). Each day, nudge a character's mood a small amount (for example 5% of the gap) toward the average of their inner ring. This makes a gloomy camp or a celebrating one without a global variable. Some network-contagion findings in that source have drawn statistical criticism, so keep the effect small. Cost: sum over the 5 to 15 inner-ring members, about 15 reads per character per day (estimate).

---

## 5. Irrationality that reads as human

**Superstition.** Skinner's pigeons, given food on a timer regardless of what they did, developed ritual-like actions; later researchers offered other explanations. Behaviour reinforced only some of the time lasts longer without reward ([Wikipedia: Superstition](https://en.wikipedia.org/wiki/Superstition)). Foster and Kokko's model argues false links can be favoured by selection: if the chance a link is real times the payoff of acting on it exceeds the cost of acting, being wrong often is still the better bet, especially when the real cue cannot be told from a false one ([Foster and Kokko 2009](https://pmc.ncbi.nlm.nih.gov/articles/PMC2615824/)). The Superstition page also notes people credit negative events to supernatural causes more than positive ones.

**Pattern P29: Cheap superstition as bad causal learning.** After an important outcome (a good hunt, a death, a flood), each witness records the 1 to 2 most salient things that happened just before (a place, an item, an animal, a person, a weather sign). Next time that cue appears, a small bias applies to the related choice. If the outcome repeats even 1 time in 3 the belief hardens (partial reinforcement); it fades only slowly. Cost is low if each character holds at most 2 to 4 "omens" (id, direction, strength), about 12 bytes, and if the bias is a plain additive term in the existing score (estimate). The cost-of-acting term from Foster-Kokko means cheap precautions (avoid a place, carry a charm) spread more than expensive ones. Players will see "he will not hunt near the dead tree since his brother died there".

**Pattern P30: Sunk cost and plan stubbornness.** People keep investing because of what they already spent, especially when personally responsible; the page lists the 1968 horse-bettor study, managers who committed more to failures they started, and a cross-species study showing sensitivity to sunk costs in humans, rats and mice ([Wikipedia: Sunk cost](https://en.wikipedia.org/wiki/Sunk_cost)). Add "investment so far" into the continue-or-switch score of long tasks (building, tending a field, a feud), weighted up by patient and stubborn temperament and by personal authorship of the plan. Persisting can be rational when there is private information or when walking away would signal weakness (same source), which suits leaders. Cost: 1 number per long task (estimate).

**Pattern P31: Loyalty over self-interest, from honour.** Bannerlord's Honor trait keeps promises at great cost and stays loyal to bad lords ([fan guide](https://www.magicgameworld.com/honor-generosity-mount-blade-ii-bannerlord/)). Use one "keeps promises" trait that adds a fixed bonus to anything the character has sworn to do. It then beats a better-scoring option, which is exactly what makes a decision look principled rather than optimal. The Mount & Blade companions page also notes that each hero likes one other hero and dislikes two ([fandom wiki](https://mountandblade.fandom.com/wiki/Heroes)), a cheap personal-taste hook: give each person 1 liked and 2 disliked random bandmates at birth or arrival, so there are always a few built-in friendships and frictions. Cost: 3 ids per character, about 3 bytes.

**Pattern P32: Ritual as anxiety management and bonding.** Ritual helps people cope with anxiety where outcomes are out of their hands, bonds groups through shared, synchronised action, and marks status changes ([Wikipedia: Ritual](https://en.wikipedia.org/wiki/Ritual)). Let a repeated omen behaviour (P29) turn into a shared ritual once 3 or more people in a band do it: it is done together at a set season or before a risky task, lowers each participant's strain a little, adds a small bond bonus among participants, and makes non-participants slightly suspect. Cost: one list of shared rituals per band (a few entries), checked once per season (estimate). The earlier report treats ritual only lightly (pemmican and food stores), so this is new.

---

## 6. How leadership, rules and culture grow out of individual behaviour

### 6.1 Band-scale facts from anthropology

- **Hadza:** camps of roughly 20 to 30 people (more than 100 at berry season), fluid membership, no formal leaders, decisions by discussion and agreement, and conflicts often solved by someone moving to another camp ([Wikipedia: Hadza](https://en.wikipedia.org/wiki/Hadza_people)). The same source notes considerable altruistic punishment.
- **Fission-fusion:** groups split into smaller foraging parties and rejoin, driven by food distance and patch size, risk, reproduction, overlap with neighbours and disputes; gossip and language keep dispersed members connected ([Wikipedia: Fission-fusion society](https://en.wikipedia.org/wiki/Fission%E2%80%93fusion_society)).
- **Dunbar:** see section 3.2; criticisms noted. The earlier report already covers the Hutterite split near 100 and Walker's finding that splits are mostly caused by internal conflict.
- **Reverse dominance:** Boehm's argument is that followers deliberately stop any adult man, including leaders, from gaining ascendancy; extreme responses include removal and, ultimately, killing, and leaders have limited authority and little economic advantage ([P2P Foundation summary of Boehm 1993](https://wiki.p2pfoundation.net/Egalitarian_Behavior_and_Reverse_Dominance_Hierarchy)). The summary page does not describe a graduated ladder.
- **Norm enforcement in practice:** Among the Ju/'hoansi, of 171 punishment episodes, 41% were outright complaints, 35% harsh criticism, 22% mockery or pantomime, and 2% involved violence; sanctions typically escalated gradually from teasing; coalitions acted in about 75% of cases and gave 77% of harsh criticism; the most common outcome was no visible response (39%), and rallying group opinion against the offender was the main active response (26% of cases, 86% of active responses); 15% led to visible reform. Women started most complaints about sharing and kin obligations ([Wiessner 2005](https://www.the-brights.net/morality/statement_3_studies/DOI/10.1007_s12110-005-1000-9.pdf)).
- **Third-party punishment** appeared in all 15 societies tested; amounts varied widely and were higher in larger, more complex societies; societies with more punishment also showed more altruism ([Wikipedia: Altruistic punishment](https://en.wikipedia.org/wiki/Altruistic_punishment)). A separate 15-society study found no group followed a purely selfish model, and that groups more tied to markets and with more payoff from cooperation played more prosocially, while individual traits did not reliably predict play ([Henrich et al., Economic Man in Cross-Cultural Perspective](https://coevolution.fas.harvard.edu/publications/economic-man-cross-cultural-perspective-behavioral)). So norms are mostly a group property, not an individual one.
- **Status routes:** dominance (coercion or threat) and prestige (earned by showing competence, with voluntary deference) are separate ways to influence ([Wikipedia: Prestige](https://en.wikipedia.org/wiki/Prestige_(sociology)), citing Henrich and Gil-White 2001).

### 6.2 Patterns

**Pattern P33: Norms as shared expectations with a cheap enforcement ladder.** A norm is a rule that the band, not the individual, holds (for example "share a big kill", "don't take from the store", "contribute to the shared fire"). Represent it as a band-level record with a strength (0 to 1), and give each person an agreement score drifted by their own behaviour and by seeing others punished or not. When someone breaks a norm and it is witnessed, the witness picks from a ladder that rises only if the behaviour repeats: (1) gossip and tease, (2) direct complaint, (3) coalition criticism, (4) refusing to share or help, (5) expulsion. Wiessner's numbers give a starting mix: most episodes stay at levels 1 to 3, violence is rare, and most complaints produce no reaction, so reform should be a minority outcome. Third-party enforcement should depend on agreeableness and on the norm's strength; high-ring friends of the offender should defend or soften. A band that has seen no punishment lets norms weaken. Cost: a few norm records per band (dozens of bytes each); per-event checks only (estimate).

**Pattern P34: Leaders are "who people listen to", moderated by levelling.** The existing sim already picks whoever the band listens to most. Add two refinements from the sources. First, track two sources of listening separately, prestige (skill, past success, generosity) and dominance (fear, size, backing), and let band norms decide which is tolerated (small egalitarian bands level dominance by gossip and mockery; larger bands, or those with stored food, allow it). Second, when a leader takes more than their share or issues unpopular orders, the leveling ladder applies to them too (mockery, then loss of followers, then exile or a challenge). This reproduces both the "Big Man" and the "reluctant leader" without hard-coding either. Cost: 2 scores per person (2 bytes), recomputed seasonally (estimate).

**Pattern P35 (culture): conformist and prestige copying.** I could not retrieve a source for conformist transmission (the Wikipedia page was unavailable), so this is flagged as a gap; the prestige route is supported by the Prestige page above. The rule is simple: when choosing between ways of doing a thing, weight each by how many of your ring use it and by the prestige of its users. The result is regional habits and taboos. Cost: one extra term in the score of any learned practice.

**Splits and fission-fusion.** Use the fission-fusion triggers listed above to drive temporary splits of foraging parties and their return in good seasons, with permanent splits when bond-weighted conflict between two sub-groups exceeds a threshold. The existing sim splits on size or grudges, which is consistent; the research adds that low-cost temporary splits should be the default response to scarcity or tension, and permanent splits the exception. Cost: a per-band graph pass at season end over the 5 to 15 inner-ring links per person, about 200 to 750 edge reads for a band of 40 to 50 (estimate).

---

## 7. What each rule costs (all figures are my estimates, not measurements)

Assumptions: bytes assume 1 byte per small number and 1 byte per id inside a band; operations are arithmetic or comparison steps, in compiled code roughly tens of millions per second per core and in plain Python about 20 to 50 times slower. The existing sim runs about 1.3 to 1.7 seconds per simulated year for 400 to 550 people (from the project spec), so there is headroom, but Python overhead matters. Memory per rule is per character.

| Rule | Memory | Per tick (typical) | When it runs |
|---|---|---|---|
| P2 / P27 mood + strain + 4 to 6 thoughts | 10 to 14 B | about 10 to 20 ops | daily |
| P3 aspiration levels (per need) | about 4 B | 5 to 15 ops, exits early | on re-think |
| P4 expertise sets options checked | 0 B | saves ops | on re-think |
| P6 habit bonus | 1 B | 1 op per option | on re-think |
| P8 / P9 risk and loss aversion | 0 B extra | 1 to 2 ops per option | on re-think |
| P10 / P12 crisis and interrupt triggers | 0 B | event only | events |
| P13 / P14 / P16 bonds, ledger, ring slots | about 100 to 200 B | event only | per interaction |
| P15 sampled daily interactions | 0 B | 1 to 3 interactions | daily |
| P17 grudges (cause, date) | 6 to 8 B each, up to 3 to 5 | event only | per wrong |
| P18 / P19 reputation by gossip | 30 to 60 B | 1 exchange | daily |
| P20 kin bias | 1 B | 1 multiply per help decision | event |
| P21 / P22 romance, jealousy | in bonds | about 1 compare per partner | daily |
| P23 / P24 traits and labels | 5 B + 2 B | label on change | rare |
| P25 trait drift | 0 B | event only | rare |
| P28 mood contagion | 0 B | about 15 reads | daily |
| P29 omens | about 12 B | 1 compare per option | on re-think |
| P30 / P31 sunk cost, promise trait, likes and dislikes | about 5 B | few ops | on re-think |
| P33 norms (band-level) | dozens of B per band | event only | event |
| P34 leader scores | 2 B | seasonal | seasonal |

Rough total: about 250 to 400 bytes per character (so 10,000 characters is about 2.5 to 4 MB), and a few dozen simple operations per character per day, most of it only when something happens. The earlier report estimated about 160 to 170 bytes for identity alone; the sums are consistent with adding relationships and mood on top. No source in this research measured these costs, so profile before committing.

---

## 8. Suggested minimal character record (suggestion only)

Group fields by how often they change. Anything under "slow" can be stored compactly and updated rarely.

**Born with (fixed or near fixed):** id; parents (2 ids); birth day; temperament scores (bold, kind, greedy, curious, patient) plus two new axes suggested by this research: **loyalty-vs-fairness** (how strongly kin and friends outrank rules) and **keeps-promises**; resilience/anxiety (how fast strain builds and fades). About 12 bytes.

**Changes slowly (season to year):** defining-trait label; skills/soul tree (existing); prestige and dominance scores; norm agreement per active norm; 0 to 4 omens; aspiration per need; habit (last task); 1 liked and 2 disliked bandmates. About 30 to 40 bytes.

**Changes often (day):** mood; strain; 4 to 6 timed thoughts (reason id, size, expiry); needs; current task; stores held. About 20 to 30 bytes.

**Social (event driven):** up to about 5 inner-ring slots and 10 middle-ring slots, each with id, opinion base, ledger, up to 3 timed reasons, and a flag for kin/partner/rival; reputation byte per known person (about 30 to 50); up to 3 to 5 grudges with cause and date; the existing 400-event memory as the source of retellable stories. About 150 to 300 bytes.

**Derived, never stored:** opinion total, labels shown to the player, "why" lines (recomputed on demand from the stored reasons).

---

## 9. Ranked: cheapest rules with the biggest believability gain

Ranking is my judgement based on the sources, cost estimates above and the fact the sim already has traits, memory, bonds and couch mode. Cheapest-and-biggest first.

1. **P1 Every visible label is a rule, with a "why" line (cost: near zero).** The most consistent lesson across DF, RimWorld and the Sims essay.
2. **P13 Opinion as a stack of timed reasons (cheap, event-only).** Gives RimWorld-style legible relationships and "he still hates her for the harvest".
3. **P18 Per-observer reputation moved by gossip (cheap, daily).** Turns the existing global-ish reputation into rumours, uneven knowledge and norm pressure; biggest social-realism gain per byte.
4. **P3 Aspiration (satisficing) levels (cheaper than optimising).** Natural desperation, drift and "good enough" behaviour with fewer computations.
5. **P8 Risk follows the larder (almost free).** Explains why starving people gamble and well-fed ones play safe; lines up with foraging theory.
6. **P6 Habit bonus and P12 re-think triggers (almost free).** Routines and stubbornness; reduce the "everyone re-optimises every day" feel.
7. **P16 Generous tit-for-tat ledger (cheap).** Stops endless feuds from small errors and gives believable favours owed.
8. **P27 Mood stack with shifted thresholds, P2 strain, and temperament-specific breaks (small).** Makes pressure produce distinct reactions per person; guard against tantrum spirals.
9. **P33 Norm ladder (few band-level records).** Produces taboos, shunning and sharing customs from existing behaviour; Wiessner data supply the mix.
10. **P17 Named grudges with a retellable cause (small).** The Nemesis/Kenshi effect.
11. **P20 Kin bias and P31 promise trait (1 byte each).** Adds principled but "irrational" choices, family feuds and tragic trade-offs.
12. **P23/P24 Defining-trait labels (tiny).** Players recognise individuals in a crowd.
13. **P29 Omens and P32 shared rituals (small, adds flavour).** Strong "human" signal; slightly risky because wrong beliefs affect survival, so test the effect size.
14. **P28 Mood contagion (small).** Camp atmosphere, small effect, daily cost.
15. **P34 Two-source leadership (tiny).** Distinguishes strongman from respected elder; the sim already has leader choice.
16. **P10 Group-seeking in emergencies; P11 sacrifice by relatedness (events only).** Rare but the most memorable moments.
17. **P22 Jealousy rival tag and P21 romance attempts (moderate).** High story value; more tuning risk.
18. **P25 Trait drift (rare).** Long-term character arcs; do after the rest.

If only three are built first: **P1, P13 and P18**, then **P3 and P8**.

---

## 10. Gaps

- **No measured costs.** Every memory and per-tick figure in sections 2 to 9 is my estimate; none of the cited sources report performance data for per-character social rules. The only hard cost data is the project's own speed note. Needs profiling.
- **Several game systems not covered by their sources.** Mount & Blade lord personality numbers, Bannerlord trait effect sizes, Kenshi's NPC personality mechanics and the Nemesis system's data model were not found in the pages read. The Mount & Blade companions page returned only like/dislike facts. No developer talk on Prom Week or Versu (the Social Physics approach to relationships) could be read beyond an abstract.
- **RimWorld thought durations** are documented as unknown on the wiki.
- **Hamilton relatedness values** for P11 (parent/sibling 0.5, cousin 0.125) are standard textbook values I did not confirm on the pages read.
- **Conformist and prestige-biased copying** (P35): I could not retrieve a source on conformist transmission, so only the prestige distinction is cited.
- **Big Five effect sizes and stability coefficients.** The retrieval of the Roberts et al. meta-analysis was blocked, so I have no numbers for rank-order stability; only the direction of change (from a Wikipedia summary).
- **Stress response sex differences** (tend-and-befriend) are described by the source as speculative with mixed evidence; I use them only as a minor cue.
- **Emotional contagion in networks** includes claims that have drawn statistical criticism (the source says so for some findings), so effect size is uncertain.
- **Boehm.** The summary I could read does not describe a graduated sanction ladder; the escalating ladder in P33 is taken from Wiessner's Ju/'hoansi data instead, and may not generalise.
- **Band-size claims** rest on Dunbar numbers that are disputed (reanalysis gave 16 to 109); the band is 30 to 50 by design so this does not change the rules above.
- **Whether players will read these rules as human at the scale of thousands** is untested. As in the earlier report, the cheapest test is a prototype of one or two bands over a few simulated years, counting distinct reputations, grudges and norms and checking that neighbours read as different people.
- **No evidence found on LLM-per-character cost beyond the earlier report.** Not repeated here.
