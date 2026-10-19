# Recovered Claude documents: intake and planning findings

October 16, 2026. This is a verification and reading record, not an approved goal or an implementation change.

## Recovery verified locally

Bundle: `../chat-and-docs/claude-missing-originals/`.

- 33 files present: 31 Project documents, `INVENTORY.md`, and `SHA256SUMS.txt`.
- Recomputed all 32 listed SHA-256 hashes, including the inventory: no missing files or mismatches.
- This checks the local files against the supplied manifest. It does not independently prove that the manifest matches the remote Claude Project.
- All three full era catalogue files are present, including Era 3, medieval to about 1750. The user's recovery message mentioned Eras 1 and 2, but the inventory and directory also include Era 3.
- The original Oct 14–15 conversation remains unavailable according to the recovery report. Recorded decisions are notes written by Claude, not a verbatim transcript of the user. Do not reconstruct quotations.
- The inventory says remaining Project documents were screened by titles and searches, not all read. Do not claim exhaustive absence of further relevant material. The recovery message says 148 remain; the inventory says 149 not exported, with one opened and excluded. This count distinction does not affect the verified 31-document bundle.

## Comparison with the local planning record

Compared decoded text line by line, preserving both copies:

| Recovered document | Local counterpart | Result |
|---|---|---|
| Master build plan | `../living-world-master-build-plan.md` | Identical text |
| Pass-2 decisions | `../decisions-pass2.md` | Identical text |
| Section-8 decisions | `../section8-decisions.md` | Identical text |
| Designs index | `../designs/00-INDEX-and-decisions.md` | Identical text |
| Unlocked SPEC | `../SPEC_living_world_v1.md` | Identical text |
| Small-world audit | `../audit-small-world-assumptions.md` | Identical text |
| Language design | `../design-language.md` | Different: exported Project copy lacks the local research-pass-2 additions, including the warning against prescribing whole-language drift rates |

A newly exported copy is not necessarily a newer design. Do not overwrite the expanded local language file with the recovered shorter one.

The later recorded decisions already establish the fictional seeded region, seed-selected latitude, climate-dependent ice, 128 m cells, a nominal 220 km region, and founders' additional starting knowledge. Older research suggestions and the unlocked SPEC do not reopen those decisions automatically. Current user instructions take precedence over all historical documents.

## Findings relevant to the autonomy discussion

These are findings about what the documents say. Their scientific citations have not been independently verified in this intake pass.

1. **Historical research and proposed game rules are mixed.** `research/2026-10-14-civilization-tech-and-npc-identity.md` explicitly labels its design suggestions. Examples include forcing broad development through multiple unlock branches, prescribing storage before crops, making stored-food ownership trigger inequality, and increasing temperament bias or rewards when too many people choose similar jobs. These are not established physical laws or evidence of user approval. The later no-steering requirement rules out adopting them to produce preferred outcomes.
2. **The behaviour report is a set of proposals, not a completed mind.** `research/2026-10-14-sim-believable-human-behaviour.md` explicitly says nothing in that research has been built or tested. P1–P35 combine ideas from games, summaries of research, and estimated weights and thresholds. A pointer to an existing memory or choice function does not prove that its proposed replacement exists.
3. **Hidden insight can enter through the catalogue.** Era 2's design notes map needs such as thirst or hunger directly to particular unknown inventions, and suggest seasonal discovery chances for combined branches. A person's need may motivate experimentation; it must not reveal a recipe, an unobserved material, or a known-to-the-developer solution. Audit the boundary between world processes and the person's own knowledge.
4. **Historical order is not automatically physical necessity.** Catalogue prerequisite lists need entry-by-entry review for actual material/process requirements, alternative methods, and assumptions. Historical first-known dates are reference metadata, not runtime deadlines or inputs for tuning invention rates. Difficulty labels are explicitly the author's judgements in Era 1, not measured discovery probabilities.
5. **The catalogue is not complete through modern technology.** The detailed Era 3 document states a ceiling around early steam and precision machining, roughly 1750. The earlier civilization overview mentions later industry and electronics, but that is not an equally detailed modern catalogue or implemented capability. The user wants later possibilities discussed; the final goal wording remains unapproved.
6. **The older starting-knowledge language differs.** Era 1 describes a 'Neanderthal-level' seed assumption and marks some entries as undecided. That research phrasing must not override the later recorded modern-human starting setup and specific start-known skills.
7. **Mechanism validation remains necessary.** Hash checks establish file integrity. Citations, historical examples, catalogue coverage, passing code tests, and convincing stories are different kinds of evidence; none alone establishes realistic autonomous learning.

## Reading coverage and next work

The local master plan, saved decision documents, brief, original SPEC, language design, design index and designs 07–35 were read in the preceding planning review, as were the land contract, small-world audit and simulation handoffs. The recovered matching documents were compared rather than needlessly treated as new plans.

This intake read the inventory, the civilization/identity overview and the human-behaviour report, and inspected catalogue introductions, structure, design suggestions and the Era 3 ceiling. It did **not** read and independently validate every catalogue entry or all 17 recovered sim research files. Further review must preserve that distinction.

Next: read the recovered subject research alongside the corresponding current audit findings, use its original sources to avoid duplicate research, and record which claims are supported, uncertain, superseded or merely proposed. Continue the existing audit scope; do not turn this intake into a new goal or a blanket implementation order for historical game suggestions.

No simulation code, recovered originals, stable copy or historical master plan was changed by this intake.
