# Living World simulation: spec and status, v1 thin slice (2026-10-14)

Status: DRAFT v1, built and running. Not locked. This is the "thin slice of the whole web" agreed in the voice sessions on Oct 14: every strand runs end to end, simply, so it can be thickened strand by strand.

Viewer (shareable page): "Anima Living World" artifact, https://claude.ai/artifact/6iheDhGhStAxMm66poB7Df (run seed 7, 100 years).
Code: moved out of the Project on Oct 14 to free space. It lives as files attached to the "Anima Living World" artifact above, under `code/` (sim.py.txt, world.py.txt, knowledge.py.txt, run.py.txt, export.py.txt, build_viewer.py.txt, viewer_template.html.txt). Drop the `.txt` to run them. This SPEC file stays here as the pointer.

## Founding principles (locked in voice, Oct 14)
1. **One seeded drive:** survive and continue (stay alive, carry your line on). Only the first generation gets it; children inherit it through birth with drift, so it can fade or change down the generations.
2. **Born with human faculties, knowing nothing.** Memory, emotion, bounded reason, speech, bonds are the equipment. Knowledge is discovered.
   - One exception, set as a switch (`dawn` in sim.py): founders arrive knowing fire and stone tools, because the research brief starts humanity "right when we came out of fire and sticks and stones". With a fully blank start every band froze in its first prairie winter. Set `dawn=()` to test a blank start.
3. **Seed ingredients, never outcomes.** No rule says "make a government" or "become nomads". Leaders, sharing cultures, feuds, splits and farming grow out of needs, temperament, memory and pressure.
4. **Realism is the test.** Physics is baked into each discovery's effect numbers; live physics only later where things move (water, floods).
5. **Code it, no AI brain per person.** Rules for the many; an AI "spotlight" only later, for one person the player talks to.

## What v1 actually does
- **World:** the real v8 terrain and water (4 m grid) averaged to 64 m cells, 128 x 128. Bare: no towns. Climate is a cold-winter prairie (mean 3 C, seasons swing plus or minus 19 C, colder north and higher, warm near the volcano). Wild plants, game, fish and wood regrow per cell. Stagnant swamp water, stone, clay and well ground come from the terrain.
- **Time:** 1 tick = 1 day, 120-day years (4 seasons of 30). Random hard winters and droughts each year.
- **Start:** 10 bands of 30 to 50 people (random), scattered irregularly on habitable ground.
- **People:** temperament (bold, kind, greedy, curious, patient), drive (survive, continue), soul tree (points in each branch from what they actually do), private memory (400 events, instant recall by cue), relationships, reputation, household.
- **Deciding:** each person scores every task against their drive, the band's real shortages, their memory (a starved winter makes them stockpile next autumn) and their soul tree. "Couch mode": an untroubled person only re-thinks every 7 days or when something changes.
- **Needs:** food (person-days), water (river, carried, swamp, rain, or well), warmth (fire, huts, clothes, huddling), health. Thirst kills in about 3 days; cold and hunger drain health.
- **Sharing or hoarding:** every time food comes in, each person decides how much goes to the common store (kindness vs greed, with a global **greed dial**). When a family is hungry and another has plenty, the one with plenty decides to help or refuse: trust and reputation follow.
- **Sickness:** illness runs a course (rises, peaks, fades). Bad water, crowding, hunger and thirst raise the risk; it spreads between people. Anyone can notice an outbreak; the leader decides: quarantine (once someone has worked out isolation), plague-doctor volunteers while the skilled healer is kept out, evacuating children and elders, an emissary bringing them home, and (rarely) a cold leader killing the sick, which the band never forgets.
- **Discovery:** 19 latent discoveries (knowledge.py) from cord, snares, drying, pemmican, huts, sewing, pottery, storage pits, wells, herbs, boats, latrines, quarantine, evacuation to planting. Discovered from prerequisites + local materials + felt pressure. Knowledge spreads by working side by side, living together, teaching, parents to children, and friendly meetings with other bands. It can be lost when everyone who knew it dies.
- **Families:** pairing by closeness, similar values, not close kin; slow births; real child mortality; inbreeding makes children frailer; people with no partner leave to join a friendly band.
- **Nature and nurture:** children blend both parents' temperament (plus drift) and, each year, drift toward how their parents actually share and act.
- **Leaders:** whoever the band listens to most (sharing, knowledge, age, being liked). Elder under 40 people, chief under 80, a council of the next three from 60. They decide camp moves, quarantine and raids.
- **Moving and splitting:** scouts remember good sites; the leader moves camp when somewhere is clearly better (stricter when the band has huts, fields or a well). Bands split when too big or over grudges; bands under 10 people join friends.
- **Between bands:** two people meet in the land; temperament decides friendly or hostile; friendships, trade, knowledge, fights, feuds, alliances and raids by hungry, bold leaders all follow and are remembered.
- **Barter:** a trade only happens on a double match (each wants what the other has spare). A good that keeps being accepted can become something like money.

## Results so far (100 years, seeds 7 and 11)
- Seed 7: all bands survived; population 397 to 532; the full climb happened: huts and quarantine in year 1, sewing year 7, drying year 16, pottery year 21, wells year 26, pemmican year 30, planting year 34, then 337 harvests.
- Seed 11: a slower world; storage pits and planting only came in years 62 to 66; population fell from 450 to about 260 before recovering.
- Earlier seed 7 run (before the merge rule): crowding after splits led to 79 raids in 18 years, then a brutal winter, and the population fell from 534 to 287. That is the kind of rise-and-fall story the sim is meant to produce.
- Barter almost never matches (1 to 2 trades a century). Money never emerged. That is an honest result of the double-match rule and the next thing to thicken.
- Speed: about 1.3 to 1.7 seconds per simulated year for 400 to 550 people on the cloud machine.

## Bugs found and fixed while building (root causes)
- Everyone died in the first winter: no fire. Fixed with the `dawn` switch and cold pressure scaled by actual temperature.
- Illness never ended without a healer, so sickness wiped bands. Fixed: illness now runs a natural course and most people recover.
- Everyone picked the same task each day (decisions used yesterday's crowding). Fixed: task loads update as each person decides.
- Bands moved camp 3 to 8 times a year. Fixed with a move cooldown and a value on huts, fields and wells.
- Leaders changed several times a year. Fixed: a challenger must clearly out-rank the current leader.
- Starving bands never looked for new land. Fixed: hunger drives scouting and the leader looks over land the band has walked.

## Not built yet (from the agreed list)
- Teachers as a deeper role, apprenticeship, and roles appearing in order by food surplus (only partly emergent now).
- Rich relationships (romance, jealousy, betrayal), council politics and corruption beyond leader choice.
- Weather beyond hard winters and droughts; floods and rivers that rise and smash settlements.
- Thousands of recipes (engine supports it; catalog is 19).
- Money emerging in practice; transport; specialization between towns.
- Level of detail for far-away bands, persistent slow mode on Tyler's PC, God-mode nudges in the viewer, following one person.

## Open decisions for Tyler
1. Keep founders starting with fire and stone tools (`dawn`), or force a blank start?
2. Year length: 120-day years make a century watchable. Change?
3. Greed dial default 1.0: leave free and watch, or test 0.5 and 1.5 side by side?
4. Which strand to thicken first: trade/money, relationships, or weather and floods?
