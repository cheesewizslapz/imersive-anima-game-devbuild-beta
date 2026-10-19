# Handoff: build the one merged catalogue

**Oct 11, 2026.** For the chat that is downloading the free asset kits (about 70 GB). Decisions below were locked by Tyler by voice tonight. Start this job **after the download finishes**: the fresh kits are the first thing the catalogue takes in. The full-library intake and the catalogue build are **one job**.

## 1. What to build

**One catalogue** that replaces the two that overlap today:
- **Garage Catalogue**: a Claude page with its own database, 399 items (reference pictures). https://claude.ai/artifact/1vtcYbU86FjuAyrScL6Puc
- **Creative Atlas**: Codex's browser tool on the PC that scans project folders and lists real model files (older counts: 364 reference cards, 426 asset records; not deduplicated). Package: `%USERPROFILE%\Documents\Codex\2026-10-09\realtime-voice-chat\outputs\Creative-Atlas-with-References.zip`, its folder `creative-atlas` beside it, and an export `C:\LocalStudio\Docs\creative-atlas-anima-garage-p0 (3).json`. Its design doc: `creative-atlas.md` in the same outputs folder.

Fold both into **one source of truth** and retire the second name. Keep every existing record (don't lose the 399 or the Atlas records); merge duplicates by fingerprint.

## 2. The core rule: tag what a thing IS, never where it ends up

The catalogue serves **all** of Tyler's projects. Never tag an item to the zone, world, planet or project it "belongs to"; that traps it there.

Tyler's example: pictures with a corrupted, demonic, green-fire, orcish war-camp look get tagged by **those characteristics**, not "skills planet". When a world needs that look, pull everything tagged that way; the same set stays free for any other project. **Worlds are built from the catalogue; the catalogue doesn't belong to any world.**

## 3. Tags (broad, reusable, about the thing itself)

| Group | Examples |
|---|---|
| **Type** | reference picture · real file (lets one list act as a mood board or a warehouse by filter) |
| **What it is** | model, texture/surface, sound, HDRI (sky light), image, font, animation, effect, kit |
| **Characteristics** | the look (rusted, glossy, crystalline, corrupted), materials (metal, wood, glass), feel, genre or era it evokes (sci-fi, dark fantasy, cartoon, photo-real, low-poly) |
| **Where it came from** | source/creator and exact licence |
| **What it's for** | prop, terrain, building, weapon, character, creature, vehicle, environment, UI |

- **Drop "mood" tags** (Tyler: too vague; use real characteristics instead). The current `mood:` group (cosy, eerie, etc.) gets mapped to characteristics or removed.
- **Drop zone and project tags** (`zone:`, `room:`, `station:`, `project:studio-garage` in the current page). Where it came from and what it's for replace them.
- No single art style exists for the game (Tyler, Oct 11): every style is welcome, so style is a characteristic tag, never a filter that excludes.

## 4. How it should look and work (Tyler's explicit ask)

- Organized very, very well; everything tagged properly.
- Find anything in a couple of clicks: clean visual cards with the picture or a preview, filters down the side, a search box.
- It should **look good**.
- Real files show a real preview (image, or a basic 3D preview for GLB/glTF as Creative Atlas already does; label it a basic preview, not a game render).

## 5. One intake path, every time

New things come in, get scanned, tagged, logged with licence, then appear in the catalogue. Same steps for every item, never dumped and sorted later:
1. Land in `C:\LocalStudio\Assets\_quarantine\`.
2. Safety scan (see section 7). Anything that runs or a `.blend` from an unknown seller: stop and ask Tyler.
3. Sort by creator into `Assets\third_party\<creator>\<pack>\`, keeping the pack's own licence/readme beside it.
4. One line per pack in `Assets\ASSET_LICENSES.csv` the same day. Columns: `asset_path,source_url,author,license_exact,credit_required,commercial_ok,modified,date_downloaded,receipt_or_order,notes`.
5. Tag and add to the catalogue, with a preview and a fingerprint (sha256) so duplicates are caught.

## 6. Build on the existing plan, don't start over

`ideas/2026-10-07-reference-catalogue-plan.md` in the Anima Project already has: tag groups, licence in fixed fields (unknown licence = never ships), one record per thing, and a card field list. Keep those. Rework its zone and project groups per section 3.

**The current Garage Catalogue record** (database collection `items`, doc id = 4-digit number; tag lists in `config/tags`; pictures stored as page assets at `/_blob/<asset id>`):
`added, aiMade, asset, basedOn, canShip, commercialOk, fingerprint, flag, h, w, id, img, kind, licence, madeBy, notes, origin, privacy, source, star, status, tags, title, use`. Tags are `group:value` strings. `canShip` is false unless the licence is known and allows it.

Whether the merged catalogue stays a Claude page (with a database) or becomes a local tool is the builder's call to propose to Tyler, with the trade-off: a page works on his phone and needs no PC; a local tool can scan folders and preview real files directly. A page can still hold real-file records (path, size, licence, preview image) without storing the big files.

## 7. Rules that stay

- Official sources only; nothing pirated or re-uploaded. Prefer `.glb`/`.gltf`/`.fbx`; treat a `.blend` from an unknown seller as code. Blender's Auto Run Python stays off. Stop at `.exe .bat .ps1 .lnk .scr` inside a zip.
- CC0 = use for anything. CC-BY needs credit. CC-BY-SA, GPL art and non-commercial licences stay out of anything that might be sold. Unknown licence never ships.
- **Sounds** (`C:\LocalStudio\Audio\sonniss-gdc2026`, 122 packs, 347 files): royalty-free, but **no AI training or AI-sound use** and no selling the raw files. Already logged, one row per pack.
- **FLUX.1-dev pictures** (ComfyUI) are non-commercial: tag them so they never ship.
- Ask Tyler before downloading anything new or adopting a tool from the web. Explain terms in plain English.
- Nothing deleted: old or replaced things go to `_to_delete` or `_archive` folders for Tyler.

## 8. Where things live

- Studio root: `C:\LocalStudio` (map in `README.txt`).
- Assets: `C:\LocalStudio\Assets` (`ASSET_RULES.md`, `ASSET_LICENSES.csv`, `third_party\`, `original\`, `_quarantine\`). Already there: Poly Haven (64 models, about 20 textures, 4 HDRIs), ambientCG (6 surfaces, images only), Kenney Starter-Kit-FPS.
- Art references: `C:\LocalStudio\ArtReferences` (concept art, catalogue zips, reference PDFs, `concept-pdf-refs-oct09` with 95 pictures already in the Garage Catalogue as items 0305 to 0399).
- Studio plan: `C:\LocalStudio\Docs\immersive-anima-studio-plan.md`.
- Handoffs: `C:\LocalStudio\Docs\handoffs\`.

## 9. Done when

- One catalogue holds every Garage Catalogue item, every Creative Atlas record and the new kits, tagged per section 3, no duplicates.
- Every real file has a licence line in `ASSET_LICENSES.csv`.
- Tyler can find a thing in two clicks and says it looks good.
- The intake path is written down and was used for the new kits.
- The old second catalogue name is retired (kept, not deleted, with a note pointing to the new one).

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
