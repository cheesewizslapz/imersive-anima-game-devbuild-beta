# Plan: the reference catalogue and how the librarian files it (Oct 7, 2026)

Status: **Tyler said yes to a mock-up (Oct 7, about 5:54 pm). Route B v1 is built as the private page "Garage Reference Board", with the 90-item first intake loaded, waiting on his review.** Size: medium, leaning big (it sets an agent's filing rules and the first slice of the asset database). Grows out of ideas/2026-10-07-studio-garage.md ("The librarian runs the catalogue") and the 7-table asset database in research/2026-10-07-creative-studio-research.md.

## Goal
One place to drop every reference and asset while Tyler plays with tools: images, 3D models, sounds, videos, tools, tutorials, prompts. Each item is findable in seconds by what it looks like, what it's for and whether it is safe to ship. The librarian keeps it tidy using fixed rules, so the catalogue doesn't decay into 500 files named "image (37).png".

Success looks like this:
- Saving an item takes under 30 seconds.
- Any item can be found by 2 tags.
- Nothing with an unknown licence can ever be marked "OK to ship".

## Six rules the design rests on
1. **One record.** Each item is one row in Anima's one database (the asset table), following the design's "the database row is the truth; files are copies" rule (GP-03). References and finished assets share that table, marked `use: reference` or `use: asset`. They don't get separate lists.
2. **Folders store, tags organise.** Files sit in a few plain storage folders. All sorting happens with tags, so moving or renaming a file never breaks anything.
3. **Fixed tag list, in groups.** Tags come from a set list split into groups (facets). The librarian may *suggest* a new tag, but it waits for Tyler's OK. This stops tag sprawl ("holo", "hologram", "holograms").
4. **Rights live in fixed fields, not tags.** Source, licence, AI-made and "based on someone else's work" are required fields with set answers. Unknown is the default, and unknown blocks shipping.
5. **Two separate dials.** The privacy label decides which AI may *read* an item. `use`, `can ship` and the audience label decide where it may *go*. A public show still isn't private: it's readable by every agent and still never ships or goes on a shared page. PRIVATE is kept for truly personal material, so the living brain doesn't go blind to the catalogue (Tyler, Oct 7: "are we gatekeeping too much?").
6. **Never delete.** Duplicates merge into one kept item and the others point to it. Old items move to the archive.

## The catalogue card (fields per item)
| Field | Answers | Filled by |
|---|---|---|
| ID | Permanent number; never changes | Code |
| Fingerprint | A code made from the file's content (a "hash"); the same file always gives the same code, so exact duplicates are caught | Code |
| Title | Short plain name | Tyler or the librarian |
| Kind | image · video · 3d-model · sound · font · palette · tool · tutorial · prompt · link | Code (from the file type), checked by the librarian |
| Use | reference (inspiration only, never ships) · asset (may ship once rights pass) | Tyler |
| Source | Where it came from: web address, or tool + model + seed + prompt for AI-made items | Code where possible (AI image files often carry their prompt and seed inside) |
| Made by | me · AI tool · other creator (name) | Tyler or the librarian |
| AI-made | no · AI-made · AI-assisted (mixed). Matches the industry photo-metadata standard (IPTC "digital source type": digital art / trained algorithmic media / composite) | Code reads it from the file when present, otherwise the librarian proposes |
| Based on someone else's work | yes/no + whose (e.g. a show's look). Yes forces `use: reference` | Librarian proposes, Tyler confirms |
| Licence | own · CC0 · CC-BY · MIT/Apache · paid licence · non-commercial · unknown | Default **unknown**; never guessed |
| Commercial OK / credit needed | yes · no · unknown | From the licence, by code |
| Tags | From the tag groups below | Librarian proposes, Tyler accepts |
| Linked to | Which project (jar), studio zone and room; which assets were made from it (used_in) | Tyler or the librarian |
| Privacy | Which AI may *read* it. INTERNAL by default (every Anima agent may read and link it). SHAREABLE when it may also appear on friend or public pages. PRIVATE only for truly personal material (people, home, documents); it stays readable by the laptop model only | Set by code on arrival (public web link → INTERNAL); Tyler can change it |
| Status | inbox → pending → filed → archived | Librarian; "filed" needs Tyler's OK until it earns rank A |
| Star | 0–3: how much Tyler likes it | Tyler only |
| Notes | Free text: why he saved it | Tyler |

## Tag groups (facets)
Tags are written `group:tag`, lowercase, with hyphens between words, e.g. `style:hand-painted`, `subject:prop`, `time:night`. Each group starts with a small seed list that grows only with Tyler's OK. The values below are starters, not a fixed list.

| Group | What it answers | Starter tags |
|---|---|---|
| subject | What's in it | prop · environment · character · interface · effect · lighting · material · vehicle · creature |
| style | How it looks | gritty-real · hand-painted · cartoon · sci-fi · stylised-3d · photo · sheet (prop or reference sheet) · comparison (control frames) · clay · pixel · woodcut · paper · graphic-novel |
| mood | How it feels | cosy · eerie · chaotic · clean · epic |
| time | Light and time of day | day · night · dusk |
| colour | Main colours | named palettes, plus single colours |
| zone | Which garage zone it's for | workbench · tool-wall · art-corner · reference-board · pocket-universe-shelf · chalkboard · gaming-pc · server-stack · media-corner · system-panels · portal · hatch · to-do-board |
| room | Which studio room uses it | 2d-art · 3d · audio · video · game · animation |
| technique | For tutorials and tools | modelling · rigging · lighting · shading · compositing · sound-design |
| project | Which project jar | studio-garage · living-world · (new projects added as they start) |

Two helper rules (borrowed from tag-based libraries such as Hydrus):
- **Synonyms:** "holo" automatically becomes `subject:interface`.
- **Parents:** a tag can imply a broader one, e.g. `subject:hologram` implies `subject:interface`.

## Naming convention (every file, from tonight)
- **Finished assets:** `project_subject_short-name_v01.ext`, e.g. `garage_prop_plasma-cutter_v03.glb`, `garage_sound_door-roll_v01.ogg`.
- **References:** `ref_2026-10-07_short-name_0042.png` (date, a short name, then the catalogue ID).
- Rules:
  - lowercase only
  - hyphens inside words, underscores between parts
  - no spaces
  - two-digit versions
  - dates written year-month-day so they sort in order
  - the same base name for an object's .blend, .glb and sprite files
- The name is for humans. The ID and fingerprint are what the system trusts, so a renamed file is still the same item.

## Storage folders (plain, few)
`catalogue/inbox/` (drop zone) · `catalogue/files/` (filed, by year-month) · `catalogue/archive/`. That's all. No deep folder trees: tags do the sorting. Backups follow Anima's existing backup plan.

## How the librarian files
1. **Intake:** an item lands in the inbox and gets an ID, fingerprint and auto-filled facts (type, size, date). It also gets the source, prompt and seed when the file carries them. Exact duplicates are merged at once.
2. **Proposal:** the librarian suggests title, kind, tags (only from the list, each with a confidence), AI-made, "based on someone else's work" and links. New tags it wants go to a "tag requests" queue.
3. **Rights check:** plain code applies the licence rules: an unknown licence or someone else's work means it can't ship, credit needed is flagged, and non-commercial stays reference only. The licence is never guessed by AI.
4. **Tyler's tap:** items sit as *pending* until he accepts them (one tap, or edit). Only at rank A may the librarian file on its own, with the usual spot checks.
5. **Upkeep (nightly tidy):**
   - merges near-duplicates (with Tyler's OK)
   - links references to the assets made from them
   - flags items still `unknown` after 7 days
   - adds a studio line to the daily digest, e.g. "studio: 12 new, 3 need licence, 1 tag request"
6. **Guardrails:** the librarian's existing rules all apply:
   - never deletes
   - web-origin text stays at hunch level
   - PRIVATE stays on the laptop (those pictures are tagged by the laptop model; everything else can use the normal tagger)
   - instruction-like text inside a file's metadata is treated as data and flagged

## Routes
| Route | What | Cost | Gives up |
|---|---|---|---|
| **A. Cheapest:** sheet + folders | A Sheets artifact with these columns, plus the three folders on the PC | C$0 | No pictures in the list; Tyler tags by hand; the AI tag suggestions aren't built in |
| **B. Pick:** a catalogue page | A private page with a picture grid and a card form: drag in an image or paste a link, add tags with one tap from the groups, filter by any tag. The AI suggests tags and Tyler accepts them. An **Export** button writes every row to a file (JSON + CSV, plain data files) that imports straight into Anima's database later | C$0 to build. AI tag suggestions use Tyler's normal Claude plan, a few seconds each | Page storage has size limits (a few thousand images is fine; very large videos are not); the page is a stepping stone, retired once the real database exists |
| C. Later, the real thing | The asset tables in Anima's database on the laptop, the librarian agent, the laptop picture tagger | C$0 running cost (local models); build effort in Anima's build order | Not available tonight |
| Rejected: a paid library app (e.g. Eagle) as the home | Good viewer, but its library would become a second record of truth, against the one-record rule | Paid licence | Lock-in, a second truth |

**Recommendation: B now, moving to C later.** B uses the exact fields and tag groups that C will have, so moving across is an import, not a rebuild. Nothing in B is thrown away except the page itself.

## Thinking ahead
- **Later needs:** 3D models and sounds (already in `kind`); the living world's build menu of Tyler's own creations (it reads `use: asset` + `room: 3d`); thousands of items (fine for SQLite); search by meaning (the design already reserves a meaning-fingerprint slot).
- **Lock-in risk:** low with B, because of the Export button. The main risk is skipping the naming rule tonight and renaming 100 files later.
- **Prepare now vs later:** the naming rule and the field list cost about 20 minutes now. Retrofitting rights fields onto hundreds of unlabelled references later costs hours, and some sources will be lost for good.

## First intake (done Oct 7, about 5:45 pm, at Tyler's ask: "keep all the art I got from Grok")
- All 90 images were pulled out of the three Grok packets, named by the convention, and tagged into a manifest with every catalogue field. The set was zipped with the three PDFs and sent to Tyler in this chat as `studio-references-2026-10-07.zip`.
- 68 are Grok originals (SHAREABLE, AI-made, reference, can't ship).
- 22 are third-party web captures: show stills, stock, film, other artists. They are INTERNAL and look-only, never shipped and never shown on friend or public pages, with their source links. (Relabelled from PRIVATE at about 5:50 pm after Tyler's gatekeeping question.)
- Every item is `pending` until Tyler accepts it.
- The notes flag frames using the dropped green-and-gold scheme or the banned drip/swirl portal look.
- When route B is built, this manifest is its first import.
- Not included: the Grok question screenshots (not art) and the ChatGPT error screenshots.

## Videos, animations and VFX (Tyler, Oct 7, about 6:05 pm: "catalogue everything so we're not remaking things")
Added to the page as version 2:
- **One card per creation, many files.** Each card holds a Files & versions list: version (v01, v02…), what the file is (original, project file, render, export, preview, frame-sequence folder, settings/preset), where it lives on the laptop, and a note. One version is marked **prime** (the canon one). Removing a file entry moves it to a kept list; it is never deleted.
- **Originals stay on the laptop, previews on the board.** The page stores pictures and short clips up to 20 MB as previews (a clip plays when you hover over its card). Big files are logged by their laptop location with "Log creation", without uploading.
- **How it was made:** tool, model/version, seed, prompt/settings, made from (other item IDs), plus **Used in**. Together these mean an item can be found, reused or rebuilt instead of remade.
- **Name your next file:** each card suggests the next file name from the naming rule (project_kind_name_version_ID), with a copy button, so the laptop files and the board always match.
- **New kinds:** video, animation, vfx, 3d-model, blend-file, file-sequence, alongside image, sound, font, palette, tool, tutorial, prompt and link.
- **Limits:** the page holds up to 25,000 items and files up to 20 MB each; total page storage is not checked. When it outgrows the page, Export (JSON + CSV, including files, versions and how-it-was-made) imports into Anima's database with the same IDs. Cloud backup of the laptop originals comes with Anima's backup plan (a few dollars a month per terabyte, price not checked).

## Must not change
The one-record rule; the librarian's never-delete, pending-until-rank and privacy rules; nothing ships with an unknown licence; references based on someone else's work never ship.

## Kill signals
- Tyler hasn't saved anything through it in 2 weeks → drop to Route A.
- Saving takes over a minute per item → cut fields.
- Tag list passes about 150 tags → prune and merge.
- AI tag suggestions are wrong more than about 1 in 3 → turn them off and tag by hand.

## Not checked
- The page's exact storage limits.
- Whether ChatGPT/Grok images carry their prompt inside the file (some tools strip it).
- The exact IPTC value name for mixed AI images: the IPTC article confirms `trainedAlgorithmicMedia`, `compositeSynthetic` and `digitalArt`.

Sources:
- [IPTC: metadata guidance for AI-generated media](https://iptc.org/news/iptc-publishes-metadata-guidance-for-ai-generated-synthetic-media/)
- [Eagle: organising with folders and tags](https://www.eagle.cool/blog/post/how-to-organize-files-with-logic)
- [Hydrus Network (tag-based library)](https://github.com/hydrusnetwork/hydrus)
