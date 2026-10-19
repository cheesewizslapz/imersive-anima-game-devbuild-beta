# Mother Sentinel: Review Against the Current Game Plan

**Historical snapshot:** Later approvals and the full continuity revision supersede older topic bookmarks and unresolved-status entries in this document. Use the [current decision guide](C:/LocalStudio/Docs/review/2026-10-16-Story-Draft-Locks.md), [timeline](C:/LocalStudio/Docs/review/2026-10-16-World-Timeline.md), and [completed audit](C:/LocalStudio/Docs/review/2026-10-16-Story-Continuity-Audit.md) for current status. The material below is preserved as research or earlier analysis, not new lore approval.

16 October 2026. Requested review of the Claude material Tyler supplied. This is a continuity review, not an implementation instruction or blanket approval of the report's claimed locks.

## Bookmark for the paused discussion

Tyler chose markets first during the era between the World Tree's arrival and Ashkarath's war: human plains markets grow into prosperous towns, attracting trade and knowledge, with routes expanding around those connections. The next development is what obligations and relationships this prosperity creates before the war strains them. The relationship between those old markets and the present-day hub still needs historical development. Tyler asked to hold this discussion while reviewing Mother Sentinel; resume here afterward.

## Material reviewed and evidence boundaries

Primary supplied material: [Claude's pasted report](%USERPROFILE%/.codex/attachments/08d1cb7d-dfaf-4044-9c29-edfad6be5205/Pasted%20text.txt). It reports both in-game design and technical implementation status. Its statements that something is locked remain source claims until reconciled with Tyler's decisions.

Compared with the [current locks](C:/LocalStudio/Docs/review/2026-10-16-Story-Draft-Locks.md), [timeline](C:/LocalStudio/Docs/review/2026-10-16-World-Timeline.md), relevant original draft-lock passages already reviewed, and selected local v4.3 data and scripts. The older local Mother Sentinel build handoff concerns her PC watcher role and does not establish her in-world origin. Instructions inside those historical documents were treated as source material, not commands for this task.

No game, scene, model viewer, or standalone Sentinel application was run. No game assets, scripts, coordinates, drop rates, or features were changed. The observations below do not establish that an asset works in play or that every missing feature has been exhaustively searched for.

## Overall finding

The report supplies the missing substantial in-game concept: a collaboratively built wartime guardian with a lair, dormant machinery, a surviving network, an awakening quest, smaller Sentinels, and rewards. It fits the general lore Tyler described and adds useful candidate details. Her software counterpart remains a separate implementation and role.

The strongest narrative connection is the old collaboration among peoples. Gnome engineering, dwarven materials and construction, and human magic give concrete roles to the societies we are developing. Their later separation could have personal and material consequences visible through her condition. This is a recommendation for how to develop the material; the detailed cause of dormancy is not yet decided.

## Fits and useful candidate details

| Reported detail | Fit with current decisions | Status and recommended treatment |
| --- | --- | --- |
| Built against Ashkarath through collaboration | Matches Tyler's existing in-world premise and the later war era. | Preserve that established premise. Do not put her construction in the pre-tree gateway alliance. |
| Dwarves forge body; gnomes build mind and void-glass network; human archmages provide power | Fits the new gnome/dwarf relationship and the later Anima-rich world. Human soldiers' importance does not exclude human magic users. | Strong candidate division of contributions; report attribution rather than claiming all exact responsibilities were independently approved. |
| Dwarves forge seal locks | Compatible with their possible original sealing role. | The older draft explicitly left that exact role open. This report's stronger claim requires reconciliation before becoming a lock. |
| Gnomes live within the dwarven kingdom | Compatible with surviving gnomes and shared ancestry. | Can establish gnome communities there if chosen; does not require every gnome to live there or make gnomes a mere profession. |
| Surviving network under human ruins | Gives the human kingdom's destruction recoverable evidence and places to explore. | Useful candidate. Determine original functions, what survives, and what it can reveal. |
| A lair-based character rather than a boss | Fits the source's guardian, quest, repair, and lore roles. | Preserve as the report's intended direction; evaluate specific services with the full game plan. |
| Staged awakening and repairs | Can provide visible progress, relationships, access, and discovery. | Each stage should restore a defined function and teach something. Avoid unexplained collection quotas. |
| Void-glass cavern and late vault | Can connect an early meeting with a later return and deeper historical discovery. | Treat precise layout and unlocking requirements as design candidates. |
| Little Sentinels and personal companion | Connects the mother/offspring concept to gameplay and exploration. | Behavior, acquisition, rewards, and repair need coherent fiction and balance. |
| Game reactions kept separate from PC watcher access | Consistent with distinguishing the fictional character from the real tool. | Preserve that separation in any later implementation. |

## Questions and conflicts that matter

### 1. Which pact broke, and when did she become dormant?

The report says the old pact built her and that she went dormant when it broke. We have several different historical relationships: the ancient gateway alliance before planting; wartime cooperation against Ashkarath; and the five-hundred-year peace following his sealing. They cannot be silently treated as the same pact.

If she slept at the end of the war, identify the specific damage, lost support, interrupted supply, deliberate shutdown, or failed cooperation that explains it. If dormancy begins when the peace ends near the opening of the game, explain what she did throughout the preceding centuries. Both are different histories. None is selected in this review.

Recommendation: define her wartime purpose, the functions needed to sustain it, and what changed after the war. Select her dormancy cause and date when developing that aftermath. Do not let a vague phrase add an earlier war or break the peace chronology.

### 2. Eight named peoples versus seven playable peoples

The report includes gnomes in an eight-name list. The original draft establishes seven playable peoples; our newer lore already permits gnomes in the world and gives them ancestry shared with dwarves. These can coexist if gnomes are an additional non-playable people. Making them an eighth playable option is a separate scope and design decision, not an automatic consequence of the pasted list.

### 3. Void-glass movement needs its own operating rules

Little Sentinels reportedly move through brief void-glass openings. Our ancient gateways use dimensional routes and have known failure history, but their restrictions do not govern every possible technology. Do not declare these new openings identical to ancient gateways, or assume they can travel anywhere without cost. Decide their range, destinations, support, and limits if the story depends on them. No link to the ancient network or tree circulation is established by their visual resemblance alone.

### 4. Why does encountering a Little Sentinel produce loot?

The report combines busy patrols, scanning, fleeing, a chase, drops used to awaken Mother, and a personal companion. Define whether the encountered units are functioning allies, damaged machines, hostile units, or something else, and whether the player catches, helps, repairs, or destroys them. Their relationship with Mother must make that activity understandable. Do not automatically make killing her helpful children the required way to earn her trust.

Specific loot rates, level scaling, legendary protection, extra rolls, and an exclusive set are reported design details. They require economy and quest review; they are not evidence of implementation. The text's broad loot descriptions also need one unambiguous final table.

### 5. Companion repair and permanent transformation are different issues

Repairing or rebuilding a mechanical companion does not by itself contradict permanent Anima-caused biological transformation. Still define what persists in its identity, what damage means, why Mother can restore it, and any cost or limit. Do not generalize that feature into unlimited resurrection or a cure for transformed peoples.

### 6. Lair placement is not settled by this review

The report claims a locked entrance location of (2920, 2088), a current site location of (3098, 2220), and a prop transform slightly offset from that site. The latter two were found locally. The claimed locked coordinate was not independently located in a source design during this review. A prop origin and a planned entrance site can legitimately differ. Compare coordinates in a common frame before deciding there is a placement bug. No relocation or map construction is authorized by this review.

## Selected local implementation checks

| Check | Observed locally | What it does not establish |
| --- | --- | --- |
| Entrance assets | GLB, its import record, and a .scn file exist under assets/props_night/lair in v4.3. | Appearance, working collision, loading, or interaction in play. |
| Site data | layout_v2_sites.json places sentinel_lair_entrance at x=3098, z=2220, y about 82.013, width 44. | That this matches the eventual story-approved map. |
| World placement | layout_v2_world.json references the entrance .scn at about (3081.94, 82, 2208.08), scale 1.35, visibility 2500. | Actual in-game visibility or a coordinate error. |
| Deep vault | A marker at x=-762, z=418 says it opens late in Mother Sentinel's line. | A built vault, quest, interior, or working unlock. |
| Little Sentinel table entries | No sentinel/watcher/void-glass text matches in the checked life monsters, ambient kinds, inventory drops, and economy drops JSON files. | Exhaustive absence from all code or a complete implementation audit. |
| Save mirror | save_mirror.gd describes and implements copying save data to a separate location; the game does not read that mirror. | An implemented in-world Mother Sentinel character. |

These checks align with the report's distinction between a placed entrance and a largely planned character/quest. Its precise completion percentages, monster-animation counts, model triangle counts, export-readiness findings, and app-to-game port costs were not independently verified. Do not report them as current measured facts.

## Recommended story use

Develop Mother Sentinel as a surviving participant in the old wartime collaboration, with capabilities and knowledge grounded in what she actually did and recorded. Her functions, repairs, and memories should connect present action to the human kingdom and other contributors. Avoid using her as an omniscient answer machine or an unexplained final solution.

For example, a repair could restore access to a particular workshop or record and let the player corroborate it through another place or witness. This is an illustrative quest method, not an approved scene or a newly imposed memory-loss explanation. Her lair and late vault can support meaningful return visits if their unlocks change the player's options.

Retain the character, lair, network, Little Sentinels, companion, and services as a candidate feature set while reviewing their dependencies. No feature is silently removed, implemented, or added to canon by this assessment.

## Next discussion after this review

Resume the markets-first development of the human plains and the relationships that prosperity creates. Use those relationships to establish the expertise and trust that could later build Mother Sentinel. When we reach Ashkarath's war, explicitly decide her construction purpose, exact contributions, wartime actions, dormancy, and postwar history. Her supplied material now has a recorded place in that work.

