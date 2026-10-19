# Creative studio research (round 4): tools, formats, workflows, licences

Date: Oct 7, 2026 · Written by Claude from eight research reports (2D art, 3D, animation and effects, video, audio, game tools, studio backbone, costs and licences) plus an overwatch check.
Status: **research only, nothing adopted.** Tyler decides the foundation before anything is built or installed.
Interactive version: the "Anima Studio Atlas" board (private artifact, Oct 7, 2026).
Prices: CAD at 1.42 per USD (Oct 6, 2026 rate). V = verified on a current page that day; U = unverified.

## Scope (Tyler's words, cleaned)
Build an all-around creative studio that gives freedom to make games, videos, pictures, animations and more. The studio comes first. The Citadel (2D PixiJS to start, built 3D-ready; nothing is locked to 2D, Tyler Oct 7) is the game/agent interface for now. Gamification ("the System") is out of scope until the studio exists; when it comes, Tyler levels by really learning and building (real skills are the top goal).

## Bottom line
- A complete studio runs at **C$0/month** on the laptop. A useful cheap setup is about **C$25–45/month**; premium is about **C$200+/month** and not needed.
- **One handoff format for the Citadel:** PNG sprite sheet + JSON data file. 2D, 3D and animation all end there.
- **Blender is the hub tool:** 3D, sprites rendered from 3D, 2D Grease Pencil animation, basic editing. Free, and output is the user's sole property (V).
- **Heavy work stays on the laptop.** The server keeps only small records (locked: database is the single record, laptop does PC chores, 6 GB server slice).
- **Real limits:** 8 GB video memory caps local AI; about 196 GB free disk caps storage.

## Recommended C$0 starter kit (proposal)
| Room | Tools |
|---|---|
| 2D art | Krita 6, Inkscape, Pixelorama, ComfyUI + Z-Image Turbo (Apache-2.0), BiRefNet (MIT) for cutouts |
| 3D | Blender 5.2 LTS (fixes to Jul 2028), Blockbench, Kenney + Poly Haven (CC0) |
| Animation & effects | GSAP (locked), PixiJS particles; frames drawn in Pixelorama/Krita |
| Video | DaVinci Resolve Free, OBS, faster-whisper (captions), auto-editor (silence cuts), HandBrake |
| Audio | Audacity 4, jsfxr + ZzFX, Freesound CC0 + Kenney audio, Kokoro (voice, Apache-2.0), DeepFilterNet, Howler.js |
| Game tools | PixiJS 8 (Citadel), Godot 4.7 (separate games, MIT), Tiled, Free Texture Packer (MIT, PixiJS export) |
| Backbone | Folders + small asset database, restic or Kopia backups, Backblaze B2 (~C$9.87/TB/mo, first 10 GB free) |

## Key findings by room

### 2D art
- Krita 6.0.4 / 5.3.4 (Sep 15, 2026, V); GIMP 3.2 (V); Affinity is free but needs a Canva account; Aseprite C$28 once (sprites usable commercially).
- Local AI on 8 GB: SDXL ~16 s/image on an RTX 4060 laptop (one source); Z-Image Turbo FP8 ~6 GB, ~15–20 s/image (U); FLUX.2 klein 4B tight (~13 GB full size, needs shrinking + offload). FLUX.2 klein 9B is non-commercial.
- Krita AI Diffusion plugin (GPL-3.0) puts local models inside Krita; install can grow to 10–50 GB.
- Traps: RMBG-2.0 (CC BY-NC), 4x-UltraSharp (CC BY-NC-SA), Recraft free tier (Recraft owns images, public, non-commercial).
- Hosted per-image: FLUX.2 klein 4B API from ~C$0.02; Nano Banana 2 ~C$0.10; gpt-image-1.5 retires Dec 1, 2026 (do not build on it).

### 3D
- Sprite factory for the Citadel: orthographic camera, transparent background, render 8 angles in Eevee, pack to sheet.
- Hunyuan3D 2.0 mini: shape only fits (~5 GB); licence excludes EU/UK/South Korea (Canada OK). TRELLIS.2 needs 24 GB. Meshy free = CC BY (credit); Tripo free = non-commercial (both paid ~C$28/mo).
- Quaternius uses its own licence (commercial OK, no reselling packs); Sketchfab varies per model.
- Desktop RTX 4060 Cycles benchmark scenes ~15–27 s/frame; laptop will be slower (U).

### Animation & effects
- Frame-by-frame + sprite sheets is the most reliable Citadel route. Spine (C$98/C$538) deferred; official PixiJS v8 runtime moved to Esoteric's repo (Feb 2026).
- Rive has no PixiJS integration. Lottie players are MIT. Revideo sends anonymous telemetry (can disable).
- Local AI video: Wan 2.2 14B Rapid ~111 s per 2 s 480×480 clip on a 4060, but in a 32 GB RAM test (Tyler has 16 GB). LTX-2.x needs 16 GB+ VRAM. Hosted: Kling free is non-commercial; Runway C$21/mo; Veo Fast ~C$1.14 per 8 s clip.
- Transparent video on Android is unproven; prefer sprite sheets on phones.

### Video
- Resolve Free: no GPU export on Windows, 8-bit only, needs HEVC extension (~C$1.42) to decode HEVC. Studio C$419 once adds GPU export and AI tools.
- OBS: NVENC H.264, CQP 20, MKV then remux to MP4.
- Exports: YouTube 1080p60 ~12 Mbps; vertical 1080×1920, 30 fps, 6–8 Mbps, burn captions, keep text out of the top 160 px and bottom 440 px.
- CapCut terms (Apr 15, 2026): broad, perpetual, sublicensable licence to submitted content; free templates/music non-commercial.
- YouTube resumable upload API survives dropped connections; rclone to B2 may restart interrupted uploads.

### Audio
- Reaper C$85 (personal), Audacity 4.0.1 GPLv3, Kokoro Apache-2.0, ACE-Step 1.5 MIT (<4 GB; ownership uncertain), Stable Audio Open Small (free under US$1M revenue).
- Traps: MusicGen weights non-commercial; Suno free non-commercial with no downloads; Udio downloads disabled; XTTS-v2 licence unconfirmed.
- Voice cloning: clone only your own voice or with written consent. Canada has no general voice right; US NO FAKES Act not law yet.
- Web delivery: Opus + MP3 fallback; browsers block sound until a tap.

### Game tools
- Godot 4.7.2 (MIT, no royalties); Phaser 4.2.1 (MIT; tutorials mostly v3); Kaplay (MIT, latest is alpha); Defold (tiny builds); Unity Personal free under US$200k (Runtime Fee cancelled); GameMaker free non-commercial, C$142 once.
- Tiled 1.12.2, LDtk 1.5.3, Free Texture Packer (MIT). Rapier JS repo moved (Jul 2026).
- Coexistence: the Citadel starts in PixiJS; other games are separate pages linked by open formats. Because the Citadel may grow into 3D later (Tyler, Oct 7), keep 3D sources (GLB) for its art from day one.
- Learning: Godot first-2D-game tutorial, GDQuest free GDScript course, Harvard CS50 Games (free).

### Studio backbone
- Asset database (7 tables): asset, version, source (tool, model, seed, workflow), licence (commercial OK, attribution, AI-made yes/no), tag, used_in, job.
- Formats: PNG/SVG/WebP/AVIF, .kra + ORA swap copy, glTF/GLB, OpenEXR (3.5.2), OTIO for cut lists.
- Versioning: dated snapshots first, then Git LFS (GitHub Free 10 GiB, 2 GB/file) or DVC. Skip Kitsu, ResourceSpace, Perforce, USD pipelines for a solo studio. Immich needs 6 GB RAM alone, so not on the server.
- ComfyUI can run overnight batches from database rows via its local API.

### Costs, licences, ownership, safety
- US: no copyright without a human author (Thaler cert denied Mar 2, 2026); prompts alone are not authorship; visible human edits and arrangement can be protected.
- Canada: CIPPIC v. Sahni (Federal Court) still undecided.
- Steam requires disclosure of AI-made content players see or hear.
- Security: use .safetensors only; ComfyUI custom nodes are full programs (a malicious pack reached the registry, 790 downloads); 1,000+ exposed ComfyUI instances were hijacked in 2026. Keep ComfyUI on localhost and updated; never on the server.
- Hardware: don't buy RAM now (DDR5 roughly tripled); no Thunderbolt, so no external GPU.

## Safe-by-default licence checklist
1. Licence type (prefer MIT, Apache-2.0, CC0). 2. Commercial use of the output allowed? 3. Revenue limit? 4. Territory limit? 5. Who owns results? 6. Do uploads grant them rights? 7. Credit required? 8. Someone else's franchise? 9. Safe file (.safetensors, vetted add-ons)? 10. Proof of human work kept? 11. Logged (source, licence, date, AI yes/no)?

## Added after the round (Oct 7, evening)
- Tyler's own picture of the finished studio: a garage lab where every object opens part of the studio (ideas/2026-10-07-studio-garage.md), inside a future walkable 3D Anima (ideas/2026-10-07-immersive-anima.md).
- Rule from Tyler: nothing locked to 2D; start simple (often 2D) and build 3D-ready so nothing needs a rebuild.

## Gaps for a later round
Resumable download plan for large models; one naming convention; a cross-room first project; laptop heat/battery on long GPU jobs; accessibility and translation; a quick phone test (speed and Android alpha video).

## Confidence
High on licences, versions and law status from official pages. Medium on third-party prices (Construct, GDevelop, Rodin, Kling, Firefly, Premiere CAD). Low on laptop-specific speeds, phone performance, FMOD terms and items marked "check". The shared web-search budget ran out near the end of several branches.

## Key sources (all opened Oct 7, 2026)
blender.org (license, requirements); krita.org; gimp.org; aseprite.org; github.com/Comfy-Org/ComfyUI; huggingface.co (Tongyi-MAI/Z-Image-Turbo, black-forest-labs/FLUX.2-klein-4B, briaai/RMBG-2.0, hexgrad/Kokoro-82M, stabilityai/stable-audio-open-small); help.bfl.ai; stability.ai/license; github.com/Tencent-Hunyuan/Hunyuan3D-2.1; github.com/microsoft/TRELLIS.2; docs.meshy.ai; tripo3d.ai/pricing; polyhaven.com/license; kenney.nl/support; quaternius.com/license; esotericsoftware.com; rive.app/pricing; gsap.com/standard-license; remotion.pro/license; blackmagicdesign.com; obsproject.com; github.com/SYSTRAN/faster-whisper; github.com/wyattblue/auto-editor; capcut.com terms; support.google.com/youtube; reaper.fm; suno.com/pricing and terms; github.com/ace-step/ACE-Step-1.5; elevenlabs.io/pricing; github.com/godotengine/godot; github.com/phaserjs/phaser; github.com/pixijs/pixijs; unity.com/runtime-fee; mapeditor.org; ldtk.io; github.com/odrick/free-tex-packer; restic.readthedocs.io; kopia.io; backblaze.com/cloud-storage/pricing; docs.github.com (Git LFS); docs.immich.app; spec.c2pa.org; scotusblog.com (Thaler); copyrightalliance.org (Part 2 summary); cippic.ca; blog.comfy.org (malicious node post-mortem); labs.cloudsecurityalliance.org (ComfyUI exposure note); tomshardware.com (RAM prices).
