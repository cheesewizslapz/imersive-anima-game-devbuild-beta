# Graphics tools for Anima: buy, borrow or build (research, Oct 6, 2026)

Research only. Nothing was installed, downloaded, signed up for or bought, and the design is unchanged. Every pick here is a proposal for Tyler's yes; anything he installs gets a security review first. This builds on archive/research/2026-10-02-3d-visuals-research.md (the 3D side: three.js, Blender, Godot, AI 3D generators), rechecks its key facts, and adds the 2D side, effects, and what we could build ourselves.

**Words used below:** *sprite* = one small picture used in a 2D scene (an agent, an icon, a building). *Sprite sheet* = many sprites packed into one image plus a small map file, so the page loads one file instead of hundreds. *Vector* = art stored as shapes and lines (SVG files), sharp at any size. *Pixel art* = art drawn dot by dot on purpose, retro look. *Rig* = a skeleton inside a 2D or 3D character so it can be animated by moving bones instead of redrawing every frame. *Particles* = lots of tiny dots or sparks moved by code (sparks, smoke, glow trails). *Procedural* = drawn by code from rules instead of by hand. *Licence*: MIT / Apache = use freely, keep the notice; GPL = the tool's own code must stay open, but **what you make with it is yours**.

## 1. Bottom line

Start with a $0 kit of four free programs and let code (written by Claude) do most of the drawing, because Anima's visuals are mostly data turned into pictures: glowing agents, quest bars, sparks when a real job starts. Hand-made art is only needed for a small set of hero pieces. Pay for nothing until a real need shows up; the two buys worth knowing about are Aseprite (US$19.99 once, only if pixel art becomes the style) and Spine Essential (US$69 once, only if characters need proper rigs).

How sure: fairly sure about the free kit and the licences (read on each tool's own page today). Less sure about speeds on his laptop; those need a short tryout.

**The real first decision is the art style, not the tools.** Neon vector, pixel art and painted art each want a different main tool. A one-evening style test (section 6) settles it before anything is installed for keeps.

## 2. The starter kit ($0, all swappable)

| Job | Pick | Cost | Licence (checked today) | Beginner difficulty | Why this one |
|---|---|---|---|---|---|
| Icons, badges, UI shapes, neon art | **Inkscape 1.4** | Free | Free and open source (licence wording not on the home page; GPL long-standing, not checked today) | Easy–Medium | Makes SVG, which the browser draws sharp at any size and code can recolour live. Best fit for a neon look. |
| Painting: concept art, backgrounds, textures, frame-by-frame animation | **Krita 5.3.4** (Sep 15, 2026) | Free | GPL for the program; FAQ: "What you create with Krita is your sole property" | Medium | Pro-grade, free forever, animation built in. |
| Pixel art and sprite animation | **Pixelorama** | Free | MIT | Easy | Free, open, exports sprite sheets, PNG, GIF; runs on Windows and even in a browser tab. |
| 3D pieces and trailers (later, from the Oct 2 research) | **Blender 5.2.2 LTS** (Sep 15, 2026) | Free | GPL program; outputs are yours | Medium (10–15 h to first useful pieces, estimate) | Confirmed still the current long-term version; 2 years of updates. |
| Packing sprites into sheets | **Free Texture Packer** | Free | MIT | Easy | Exports PixiJS's own sheet format; has a web version, so nothing to install to try it. |

Effects (sparks, glows, bursts) need **no extra program**: PixiJS v8 now has its own built-in particle system (ParticleContainer, "hundreds of thousands or even millions of particles", marked experimental), plus pixi-filters for glow and shockwaves and GSAP for smooth motion. All MIT/free, all already in the plan.

## 3. Paid options, and when they'd earn their keep

| Tool | Price (checked today) | What you'd get | Verdict |
|---|---|---|---|
| **Aseprite** | US$19.99 minimum for the ready-made installer; can be compiled from source free for your own use (its own EULA, not open source; can't be shared) | The best-loved pixel-art tool | Only if the style test picks pixel art and Pixelorama feels limiting. One-time cost, files stay standard PNG/sprite sheets. |
| **Spine** (2D rigs) | Essential US$69 (was $99), Professional US$379; runtimes free to use with a licence; Enterprise required over US$500k a year revenue | Smooth skeletal animation for 2D characters, PixiJS runtime | Later, only if the Citadel's crew need rich character animation. Lock-in: its file format is its own; the runtime can't go into new products without a current licence. |
| **Rive** (interactive animations) | Free plan ships with a Rive splash screen; Cadet US$9/seat/month removes it; Voyager US$32 | Animated, clickable buttons and characters that react to data; web runtime is MIT | Interesting for animated UI later. The splash screen makes the free plan a tryout only; a monthly bill forever otherwise. |
| **Meshy / Tripo** (AI 3D) | From the Oct 2 research: about US$20/month for private, owned outputs | One-off hero 3D props | Unchanged: later, one paid month only if needed. |

## 4. What we can build ourselves (and what we shouldn't)

This is where Anima gets the most for the least. The rule of thumb: **build the parts that turn data into pictures; borrow the parts that are an art program.**

**Worth building (C$0, Claude writes it, Tyler approves):**
1. **Procedural art in code.** Agents, ranks, badges, buildings and the living brain drawn by PixiJS Graphics, SVG and shaders from rules: rank S gets a gold ring, a busy agent pulses, a failing job turns red. Nothing to draw by hand, every look changeable in one line, and it can never show decoration that isn't backed by a real event (the honest-visuals rule). This should be the default.
2. **Our own effects library.** A small file of named effect presets ("job started", "rank up", "alert") on top of PixiJS's built-in particles, pixi-filters and GSAP. Replaces separate effect editors. The old pixi particle-emitter library gives no PixiJS v8 support note, so building on the built-in system is the safer route.
3. **A sprite sheet script.** A short script that packs a folder of PNGs into a PixiJS sheet, so new art flows in without clicking through a program. Free Texture Packer covers this by hand; the script matters once art arrives often.
4. **Claude-written Blender scripts.** For 3D pieces: Claude writes a short Python script, Tyler pastes it into Blender's Scripting tab, the model appears. Same result as the "AI drives Blender" add-on with no open network port (from the Oct 2 research).
5. **A small preview page.** One private page showing every sprite and effect on a phone-sized screen, so new art is checked on the phone before it ships.

**Worth trying, on the laptop (free, test first):**
6. **Local AI image generation** for concept art and sprite drafts: ComfyUI (GPL program, "as low as 4GB vram + 8GB ram" per its own page) with FLUX.1 schnell (Apache 2.0, commercial use allowed). Fits the free-first rule and keeps pictures on the PC. How fast it runs on an 8 GB card is **not checked**; the full FLUX model is large and likely needs a slimmed-down copy. Outputs are drafts to clean up in Krita or Inkscape, not final art. Shares the graphics card with games and the laptop model, so it joins that schedule.

**The bigger build-our-own idea already on the shelf:** Tyler's "Creative Studio" (ideas shelf, Oct 4): one home-made interface that drives these free tools (Blender, Krita, Inkscape, Pixelorama, local AI) through their own scripting and command lines, so making a picture, sprite, effect or clip happens from one place. Items 1 to 6 above are its first bricks; the kit in section 2 is what it would drive. Still later, not in the build order.

**Not worth building:** a paint program, a 3D modeller, a 2D rigging editor, or our own image AI. Each is years of work, and free versions already exist.

## 5. Thinking ahead (lock-ins and swap-outs)

- **Keep everything in open file types:** SVG, PNG, sprite-sheet JSON, .glb, .blend, .kra. Any tool above can be swapped without redoing the art.
- **One thin "look layer"** between Anima's events and the drawing code (already in the plan as the scene adapter). Swap PixiJS for something else later and only that layer changes.
- **Lock-ins to avoid now:** Spine's file format and runtime licence, Rive's monthly plan, and any tool that hosts your art on its servers.
- **Licences to watch:** GPL tools are fine to use; their outputs are yours. Never paste GPL code into Anima's own pages. AI 3D free tiers (Meshy CC BY, Tripo non-commercial) from the Oct 2 research still apply.
- **Cost to prepare now vs later:** $0 now. The only spend this could lead to is US$19.99 or US$69 one-time, each only after a real need.

## 6. Cheapest proof: one evening, nothing kept installed

1. **Style test (no installs):** Claude makes three tiny mock-ups of the same Citadel corner in a private page: neon vector, pixel art and painted. Tyler picks on his phone. The pick decides the main tool (Inkscape, Pixelorama or Krita).
2. **Code-drawn agent:** one agent card drawn entirely by code, with a rank ring and a pulse tied to a fake "working" toggle, to see how far procedural art goes before any hand art is needed.
3. **One burst effect:** a "job started" spark burst using PixiJS's built-in particles, checked on the phone for smoothness.

## 7. Open questions for Tyler

1. Which art style (the style test answers it)?
2. Learn one art program himself, or let code and AI drafts do most of it and only touch up? (Either works; learning Inkscape or Krita pays off across every future project.)
3. Try local AI image generation on the laptop, or wait until the laptop model's tryout at step 8?

## 8. Not checked

Inkscape's release date and exact licence wording (home page shows neither); Pixelorama's version and date; PixiJS's current version number; Rive runtime use without a build step; FLUX schnell speed and fit on 8 GB; ComfyUI and Hunyuan3D speeds on this laptop (one 2026 write-up says Hunyuan3D's smallest models need about 8–10 GB, so it may not fit); all learning-time estimates.

## 9. Sources (pages opened Oct 6, 2026)

1. blender.org/download (5.2.2 LTS, Sep 15, 2026)
2. krita.org/en (5.3.4, Sep 15, 2026; free, GPL) and docs.krita.org/en/KritaFAQ.html (artwork ownership)
3. github.com/Orama-Interactive/Pixelorama (MIT, sprite-sheet export, platforms)
4. aseprite.org/faq (US$19.99; source compile for own use; EULA)
5. esotericsoftware.com/spine-purchase (Spine prices, revenue limit, runtime terms)
6. rive.app/pricing (plans, splash screen) and github.com/rive-app/rive-wasm (MIT runtime)
7. pixijs.com/8.x/guides/components/scene-objects/particle-container (built-in particles, experimental)
8. github.com/pixijs/particle-emitter (MIT; no v8 support note) and github.com/pixijs/pixijs (MIT)
9. github.com/odrick/free-tex-packer (MIT, PixiJS export, web version)
10. inkscape.org (1.4, free)
11. github.com/Comfy-Org/ComfyUI (GPL-3.0, low-memory claim, Windows/NVIDIA)
12. huggingface.co/black-forest-labs/FLUX.1-schnell (Apache 2.0, commercial use)
13. tspi.at/2026/05/01/opensource3dassets.html (Hunyuan3D memory needs, May 2026)
14. archive/research/2026-10-02-3d-visuals-research.md (the 3D side, still valid)
